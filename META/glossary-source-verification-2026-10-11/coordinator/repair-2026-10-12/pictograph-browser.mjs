import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {fileURLToPath, pathToFileURL} from 'node:url';
const root = process.cwd();
const output = path.dirname(fileURLToPath(import.meta.url));
const require = createRequire(path.join(root, 'tests/dashboard-smoke.js'));
const puppeteer = require('puppeteer');
const {GLOSSARY_HTML} = await import(pathToFileURL(path.join(root, 'dashboard/src/html/glossary.js')));
const source = JSON.parse(fs.readFileSync(path.join(root, 'dashboard/src/data/glossary-entries.json')));
const ids = source.filter(e => /^\s*<svg\b/i.test(e.html)).map(e => e.id);
const browser = await puppeteer.launch({headless: true,
  executablePath: process.env.PUPPETEER_EXECUTABLE_PATH || puppeteer.executablePath('chrome'),
  args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader']});
const checks = [];
try {
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.setRequestInterception(true);
  page.on('request', request => request.url().startsWith('http') ? request.abort() : request.continue());
  for (const width of [1280, 390]) {
    await page.setViewport({width, height: 900});
    await page.setContent(GLOSSARY_HTML, {waitUntil: 'domcontentloaded'});
    const measures = await page.evaluate(ids => ids.map(id => {
      const article = document.querySelector('[data-entry="' + id + '"]');
      const svg = article.querySelector('.glossary-entry-heading > .plain-svg > svg');
      return {id, width: svg?.getBoundingClientRect().width,
        hidden: svg?.parentElement.getAttribute('aria-hidden'),
        stray: article.querySelector(':scope > svg') !== null};
    }), ids);
    for (const item of measures) {
      assert.equal(item.hidden, 'true', item.id + ' is hidden from assistive technology');
      assert.equal(item.stray, false, item.id + ' has no column-width pictograph');
      assert.equal(item.width, width > 700 ? 74 : 54, item.id + ' renders at its intended size');
    }
    await page.evaluate(() => document.getElementById('empirical-lens').scrollIntoView());
    await page.screenshot({path: path.join(output, 'pictograph-' + width + '.png')});
    checks.push({viewport_width: width, checked: measures.length, pictograph_width: measures[0].width});
  }
  assert.equal(errors.length, 0, errors.join('\n'));
  fs.writeFileSync(path.join(output, 'pictograph-browser.json'), JSON.stringify({
    scope: 'Local generated glossary HTML with external requests blocked; no deployment.',
    checks, page_errors: errors, passed: true
  }, null, 2) + '\n');
  console.log('PASS: ' + ids.length + ' pictographs have aria-hidden wrappers and 74px desktop / 54px phone sizing; no page errors.');
} finally {
  await browser.close();
}

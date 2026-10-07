#!/usr/bin/env node
// Behavioral checks for the audited data, filters, failure state and navigation.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const puppeteer = require('puppeteer');
const base = process.argv[2] || 'http://127.0.0.1:8793';
const out = process.env.SIDEQUEST_SCREENSHOT_DIR || '/tmp';
async function waitFor(page, selector) {
  for (let i = 0; i < 80; i++) {
    if (await page.evaluate(s => !!document.querySelector(s), selector)) return;
    await new Promise(r => setTimeout(r, 100));
  }
  throw new Error('Missing selector: ' + selector + ' / ' + await page.evaluate(() => document.body.innerText.slice(0, 1500)));
}

(async () => {
  const response = await fetch(base + '/api/openai-math');
  assert.equal(response.status, 200);
  const data = await response.json();
  assert.equal(data.families.length, 372);
  assert.equal(data.counts.challenges, 405);
  assert.deepEqual(data.counts.tiers, { T3: 61, T4: 278, T1: 20, T2: 13 });
  const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
  try {
    const page = await browser.newPage();
    await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.setViewport({ width: 1440, height: 1050 });
    await page.goto(base + '/openai-math', { waitUntil: 'networkidle0' });
    console.log('Loaded sidequest document');
    await waitFor(page, '#loaded:not([hidden])');
    assert.equal(await page.$$eval('.family', rows => rows.length), 372);
    assert.equal(await page.$$eval('#action-list .card', rows => rows.length), 17);
    await page.select('#family-tier', 'T1');
    assert.equal(await page.$$eval('.family', rows => rows.length), 20);
    await page.type('#family-search', 'Kolmogorov');
    await new Promise(r => setTimeout(r, 250));
    assert.ok((await page.$$eval('.family', rows => rows.length)) > 0);
    await page.click('.family summary');
    await waitFor(page, '.family[open] .family-content');
    assert.ok(await page.$('.family[open] a[href*="adc7f1241b42"]'));
    const url = page.url();
    await page.reload({ waitUntil: 'networkidle0' });
    assert.equal(page.url(), url);
    assert.equal(await page.$eval('#family-tier', n => n.value), 'T1');
    await page.click('#reset-filters');
    assert.equal(await page.$$eval('.family', rows => rows.length), 372);
    await page.type('#family-search', 'no-such-family-xyz');
    await waitFor(page, '#family-list .empty');
    await page.click('#reset-filters');
    await page.evaluate(() => window.scrollTo(0, 0));
    await page.screenshot({ path: out + '/openai-math-desktop.png' });
    for (const width of [390, 768]) {
      await page.setViewport({ width, height: 844 });
      await new Promise(r => setTimeout(r, 100));
      const geometry = await page.evaluate(() => ({ width: innerWidth, scroll: document.documentElement.scrollWidth, bad: [...document.querySelectorAll('main *')].filter(n => n.getBoundingClientRect().right > innerWidth + 1).map(n => ({ tag:n.tagName, text:n.textContent.slice(0,70), right:n.getBoundingClientRect().right })).slice(0,5) }));
      assert.ok(geometry.scroll <= geometry.width + 1, 'no horizontal overflow at ' + width + ': ' + JSON.stringify(geometry));
      await page.screenshot({ path: out + '/openai-math-' + width + '.png' });
    }
    await page.setViewport({ width: 1440, height: 1050 });
    await page.setRequestInterception(true);
    page.on('request', req => {
      const url = req.url();
      if (url.startsWith(base)) {
        if (url.includes('/api/') && !url.endsWith('/api/openai-math')) req.respond({ status: 200, contentType: 'application/json', body: '{}' });
        else req.continue();
      } else if (req.resourceType() === 'script') req.respond({ status: 200, contentType: 'text/javascript', body: '' });
      else req.abort();
    });
    await page.goto(base + '/', { waitUntil: 'networkidle0' });
    await waitFor(page, '.stickbug-speech[href="/openai-math"]');
    await page.click('#nav-more-btn');
    assert.ok(await page.$('#nav-more-popover a[href="/openai-math"]'));
    await page.setViewport({ width: 390, height: 844 });
    await page.reload({ waitUntil: 'networkidle0' });
    await page.click('#tab-more-toggle');
    assert.ok(await page.$('.tab-more-sheet a[href="/openai-math"], #tab-more-sheet a[href="/openai-math"], #tab-more-menu a[href="/openai-math"]'), 'phone More exposes sidequest');
    assert.deepEqual(errors, [], 'no page errors');

    const broken = await browser.newPage();
    await broken.setRequestInterception(true);
    broken.on('request', req => req.url().endsWith('/api/openai-math') ? req.respond({ status: 503, body: 'unavailable' }) : req.continue());
    await broken.goto(base + '/openai-math', { waitUntil: 'networkidle0' });
    await waitFor(broken, '#loading.error');
    assert.equal(await broken.$eval('#loaded', n => n.hidden), true, 'failed data never displays success');
    console.log('PASS: data totals, 372-family rendering, T1/search/reset/deep-link filters, details, desktop/tablet/phone layout, both More menus, stick-bug link, API failure state and no page errors.');
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });

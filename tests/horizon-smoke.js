#!/usr/bin/env node
// Session Horizon smoke test — v2, more defensive
// Loads the scene and captures console before the page can die.

const puppeteer = require('puppeteer');
const path = require('path');

const URL = process.env.HORIZON_URL || 'http://localhost:8765/index.html';

(async () => {
  const browser = await puppeteer.launch({
    args: [
      '--no-sandbox',
      '--disable-setuid-sandbox',
      '--use-gl=swiftshader',
      '--enable-webgl',
      '--ignore-gpu-blocklist'
    ],
    headless: 'new',
    protocolTimeout: 60000
  });
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 900, deviceScaleFactor: 1 });

  const errors = [];
  const warnings = [];
  const logs = [];

  page.on('console', msg => {
    const text = msg.text();
    if (msg.type() === 'error') errors.push(text);
    else if (msg.type() === 'warning') warnings.push(text);
    else logs.push('[' + msg.type() + '] ' + text);
  });
  page.on('pageerror', e => errors.push('PAGE_ERROR: ' + (e.stack || e.message || e)));
  page.on('requestfailed', req => {
    errors.push('REQ_FAIL: ' + req.url() + ' -> ' + (req.failure()?.errorText || '?'));
  });

  console.log(`-> loading ${URL}`);
  try {
    const response = await page.goto(URL, { waitUntil: 'domcontentloaded', timeout: 20000 });
    console.log(`   http status: ${response.status()}`);
  } catch (e) {
    console.log('   goto error:', e.message);
  }

  // small wait so ES modules import + run
  await new Promise(r => setTimeout(r, 2500));

  // DOM assertions (guarded with try)
  let domState = null;
  try {
    domState = await page.evaluate(() => {
      const out = {};
      out.loading_hidden = document.getElementById('loading')?.classList.contains('hidden');
      out.error_shown = document.getElementById('error')?.classList.contains('shown');
      out.error_text = document.getElementById('error')?.innerText || '';
      out.panel_present = !!document.getElementById('panel');
      out.scene_canvas = !!document.getElementById('scene');
      out.thread_canvas = !!document.getElementById('threads');
      out.horizon_global = !!window.__horizon;
      if (window.__horizon) {
        out.node_count = window.__horizon.graph?.nodeList?.length ?? 0;
        out.edge_count = window.__horizon.graph?.edges?.length ?? 0;
      }
      return out;
    });
  } catch (e) {
    console.log('   evaluate error:', e.message);
  }

  console.log('\n-- DOM / scene state --');
  console.log(JSON.stringify(domState, null, 2));

  if (errors.length) {
    console.log('\n-- CONSOLE / PAGE ERRORS --');
    errors.slice(0, 12).forEach(e => console.log('  ✗ ' + e.slice(0, 800)));
  }
  if (logs.length) {
    console.log('\n-- console logs --');
    logs.slice(0, 10).forEach(l => console.log('  ' + l));
  }

  // Screenshot
  try {
    const shotPath = path.join(__dirname, 'horizon-screenshot.png');
    await page.screenshot({ path: shotPath, fullPage: false });
    console.log(`\n-> screenshot saved: ${shotPath}`);
  } catch (e) {
    console.log('   screenshot error:', e.message);
  }

  await browser.close();

  if (errors.length) process.exit(1);
  if (domState && domState.error_shown) process.exit(2);
  console.log('OK');
})();

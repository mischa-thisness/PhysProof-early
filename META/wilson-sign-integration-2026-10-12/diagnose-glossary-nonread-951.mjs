// PRIVATE diagnostic only. Root launches once after review. No interactions or publication.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
const root = '/home/mischa/projects/PhysProof';
const R = path.join(root, '.git/loop-start-receipts/20261012T060018Z');
const base = 'https://physproof.thisness.us';
const output = path.join(R, 'glossary-nonread-951-diagnostic');
const hash = b => crypto.createHash('sha256').update(b).digest('hex');
const priorPath = path.join(R, 'public-glossary-951-checks-v5/new-terms/interaction-receipt.json');
const priorHash = '1e45375003eff7fb71bc21bc0460e7f09d0d503bf6da22d146715ffb55711056';
assert.equal(hash(fs.readFileSync(priorPath)), priorHash);
fs.mkdirSync(output, { recursive: false });
// Never retain query, fragment, credentials, request headers, or request bodies.
function cleanURL(value) {
  try {
    const u = new URL(value);
    if (!['http:', 'https:'].includes(u.protocol)) return u.protocol;
    return u.origin + u.pathname;
  } catch { return '[non-URL]'; }
}
function initiatorURLs(initiator) {
  const result = new Set();
  function visit(node, depth = 0) {
    if (!node || depth > 12) return;
    if (typeof node.url === 'string' && node.url) result.add(cleanURL(node.url));
    for (const frame of node.callFrames || []) {
      if (typeof frame.url === 'string' && frame.url) result.add(cleanURL(frame.url));
    }
    visit(node.stack, depth + 1); visit(node.parent, depth + 1);
  }
  visit(initiator); return [...result];
}
const puppeteer = createRequire(path.join(root, 'tests/dashboard-smoke.js'))('puppeteer').default;
const env = { ...process.env }; delete env.VK_LOADER_DRIVERS_SELECT; delete env.VK_LOADER_DRIVERS_DISABLE;
const launch = { headless: true, env, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
  '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-gpu-compositing'] };
if (!puppeteer.configuration.executablePath && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
const icd = path.join(path.dirname(launch.executablePath || puppeteer.executablePath()), 'vk_swiftshader_icd.json');
if (!env.VK_ICD_FILENAMES && fs.existsSync(icd)) env.VK_ICD_FILENAMES = icd;
const started = new Date().toISOString();
const requests = [], pageErrorNames = [], interceptionErrors = [];
let browser, failureName = null, status = null;
try {
  browser = await puppeteer.launch(launch);
  const page = await browser.newPage();
  await page.setCacheEnabled(false);
  await page.setViewport({width:1280,height:940});
  page.on('pageerror', e => pageErrorNames.push(e.name || 'Error'));
  await page.evaluateOnNewDocument(() => { localStorage.setItem('physproof_welcome_dismissed', '1'); localStorage.setItem('theme', 'light'); });
  await page.setRequestInterception(true);
  page.on('request', r => {
    // Abort non-read methods FIRST, even when reporting an initiator fails.
    if (!['GET', 'HEAD'].includes(r.method())) {
      const aborted = r.abort();
      let initiators = [];
      try { initiators = initiatorURLs(r.initiator()); } catch { interceptionErrors.push('initiator-unavailable'); }
      const u = new URL(r.url());
      requests.push({method:r.method(), path:u.pathname, resourceType:r.resourceType(), initiator_urls:initiators});
      void aborted.catch(() => interceptionErrors.push('abort-failed'));
      return;
    }
    const u = new URL(r.url());
    let operation;
    // Match v5's disclosed external-asset policy; same-origin reads remain actual HTTP.
    if (u.origin !== base && !['data:', 'blob:'].includes(u.protocol)) {
      if (r.resourceType() === 'script') operation = r.respond({contentType:'application/javascript',body:''});
      else if (r.resourceType() === 'stylesheet') operation = r.respond({contentType:'text/css',body:''});
      else operation = r.abort();
    } else operation = r.continue();
    void operation.catch(() => interceptionErrors.push('read-interception-failed'));
  });
  const response = await page.goto(base + '/glossary', {waitUntil:'domcontentloaded',timeout:60000});
  status = response.status(); assert.equal(status,200);
  // One page load only; allow attempted deferred requests to reach the abort handler.
  await new Promise(resolve => setTimeout(resolve,8000));
  assert.deepEqual(interceptionErrors,[]);
} catch (e) { failureName = e.name || 'Error'; }
finally {
  if (browser) await browser.close();
  fs.writeFileSync(path.join(output,'diagnostic.json'), JSON.stringify({
    schema_version:1, started_at:started, finished_at:new Date().toISOString(),
    verdict:failureName?'DIAGNOSTIC_FAILED':'DIAGNOSTIC_COMPLETE', failure_name:failureName,
    diagnostic_source_sha256:hash(fs.readFileSync(fileURLToPath(import.meta.url))),
    prior_v5_interaction_receipt_sha256:priorHash, page_loads:1, route:'/glossary', http_status:status,
    attempted_non_read_requests:requests, page_error_names:pageErrorNames, interception_errors:interceptionErrors,
    scope:'One actual public page load. Every non-GET/HEAD request is aborted before reporting. Only method, pathname, resource type and sanitized initiator URLs are recorded per request; no request headers, bodies, query values or fragments are retained. External assets follow the v5 blocking policy. No interactions, publication or product changes. This is a diagnostic, not a browser acceptance PASS.'
  },null,2)+'\n',{flag:'wx'});
}
if (failureName) process.exitCode=1;
console.log(failureName ? 'Diagnostic failed; inspect sanitized receipt.' : 'Diagnostic complete; inspect sanitized receipt.');

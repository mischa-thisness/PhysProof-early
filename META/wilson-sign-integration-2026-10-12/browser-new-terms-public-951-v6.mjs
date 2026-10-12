// Optional public read-only interaction check. Explicit root launch after 951 byte readback.
// Live HTML/runtime are never replaced. Only the trigger sentence is browser-local;
// external assets are blocked and disclosed, so this is not a CDN availability test.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { createRequire } from 'node:module';
import { spawnSync } from 'node:child_process';
const root = '/home/mischa/projects/PhysProof';
const R = path.join(root, '.git/loop-start-receipts/20261012T060018Z');
const base = 'https://physproof.thisness.us';
const at = process.argv.indexOf('--output-dir');
assert.ok(at >= 0 && process.argv[at + 1], 'Explicit new receipt directory required');
const output = path.resolve(process.argv[at + 1]);
assert.equal(path.dirname(output), path.join(R, 'public-glossary-951-checks-v6'));
fs.mkdirSync(output, { recursive: false });
const hash = b => crypto.createHash('sha256').update(b).digest('hex');
const priorRaw = fs.readFileSync(path.join(R, 's951-public-byte-readback-v2.json'));
const prior = JSON.parse(priorRaw);
assert.equal(prior.session_id,951); assert.equal(prior.schema_version,2); assert.equal(prior.all_verified,true);
const diagnosticSHA = 'da92a2314150b0afcafe3d4451b239bf388d5982e83b586d347854144dde2c20';
const diagnosticPath = path.join(R,'glossary-nonread-951-diagnostic/diagnostic.json');
const diagnosticScriptPath = path.join(R,'diagnose-glossary-nonread-951.mjs');
const diagnosticScriptSHA = 'dd746aa9c4057e47436542d809ae4a86c847d3ea266c8bb197266d6a35d8e9bc';
assert.equal(hash(fs.readFileSync(diagnosticPath)),diagnosticSHA);
assert.equal(hash(fs.readFileSync(diagnosticScriptPath)),diagnosticScriptSHA);
assert.equal(JSON.parse(fs.readFileSync(diagnosticPath)).verdict,'DIAGNOSTIC_COMPLETE');
assert.equal(hash(fs.readFileSync(path.join(R,'public-glossary-951-checks-v5/new-terms/interaction-receipt.json'))),
  '1e45375003eff7fb71bc21bc0460e7f09d0d503bf6da22d146715ffb55711056');
// Only reporting is sanitized; classification compares original initiator URLs exactly.
function cleanURL(value) {
  try { const u = new URL(value); return ['http:','https:'].includes(u.protocol) ? u.origin + u.pathname : u.protocol; }
  catch { return '[non-URL]'; }
}
function rawInitiatorURLs(initiator) {
  const urls = new Set();
  function visit(node, depth = 0) {
    if (!node || depth > 12) return;
    if (typeof node.url === 'string' && node.url) urls.add(node.url);
    for (const frame of node.callFrames || []) if (typeof frame.url === 'string' && frame.url) urls.add(frame.url);
    visit(node.stack,depth+1); visit(node.parent,depth+1);
  }
  visit(initiator); return [...urls];
}
function knownBlockedJSD(method, url, resourceType, initiators) {
  const prefix = '/cdn-cgi/challenge-platform/h/g/jsd/oneshot/';
  const suffix = url.pathname.startsWith(prefix) ? url.pathname.slice(prefix.length) : '';
  return method === 'POST' && resourceType === 'xhr' && url.origin === base
    && !url.username && !url.password && !url.search && !url.hash
    && /^[A-Za-z0-9._~:/-]{1,2048}$/.test(suffix)
    && suffix.split('/').every(part => part && part !== '.' && part !== '..')
    && initiators.length === 1
    && initiators[0] === base + '/cdn-cgi/challenge-platform/scripts/jsd/main.js';
}
const expected = new Map(prior.rows.filter(r => r.kind === 'compiled_worker_response').map(r => [r.route,r.compiled_response_sha256]));
assert.deepEqual([...expected.keys()].sort(),['/glossary','/glossary-tooltips.js'].sort());
const curlTransportPath = path.join(R,'verify-glossary-html-transport-951.py');
assert.equal(hash(fs.readFileSync(curlTransportPath)),prior.transport_verifier_sha256);
const browserTransportSHA = '977c39ecae713c7a46d1a828ba755708dd9c7946ee54474553a96a85a69d3fb8';
const transportPath = path.join(R,'verify-glossary-browser-transport-951-v3.py');
assert.equal(hash(fs.readFileSync(transportPath)),browserTransportSHA);
assert.equal(prior.artifacts_directory,path.join(R,'s951-public-byte-readback-v2-artifacts'));
const expectedHTML = fs.readFileSync(path.join(prior.artifacts_directory,'glossary.expected'));
assert.equal(hash(expectedHTML),expected.get('/glossary'));
function verifyHTML(body,headers,stem) {
  fs.writeFileSync(path.join(output,stem+'.public.html'),body,{flag:'wx'});
  fs.writeFileSync(path.join(output,stem+'.headers.json'),JSON.stringify(headers,null,2)+'\n',{flag:'wx'});
  assert.equal(hash(fs.readFileSync(transportPath)),browserTransportSHA);
  const verified = spawnSync('python3',[transportPath],{input:JSON.stringify({expected_base64:expectedHTML.toString('base64'),
    public_base64:body.toString('base64'),headers}),encoding:'utf8',maxBuffer:16*1024*1024});
  assert.equal(verified.status,0,verified.stderr);
  const result = JSON.parse(verified.stdout);
  const normalized = Buffer.from(result.normalized_base64,'base64'), insertion = Buffer.from(result.insertion_base64,'base64');
  delete result.normalized_base64; delete result.insertion_base64;
  assert.equal(result.underlying_worker_body_equal,true);
  assert.equal(hash(normalized),expected.get('/glossary'));
  assert.equal(hash(body),result.public_sha256);
  fs.writeFileSync(path.join(output,stem+'.insertion.html'),insertion,{flag:'wx'});
  return result;
}
const puppeteer = createRequire(path.join(root, 'tests/dashboard-smoke.js'))('puppeteer').default;
const env = { ...process.env }; delete env.VK_LOADER_DRIVERS_SELECT; delete env.VK_LOADER_DRIVERS_DISABLE;
const launch = { headless: true, env, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage',
  '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--disable-gpu-compositing'] };
if (!puppeteer.configuration.executablePath && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
const icd = path.join(path.dirname(launch.executablePath || puppeteer.executablePath()), 'vk_swiftshader_icd.json');
if (!env.VK_ICD_FILENAMES && fs.existsSync(icd)) env.VK_ICD_FILENAMES = icd;
const browser = await puppeteer.launch(launch);
const results = [], errors = [], blocked = [], sources = [], interceptionErrors = [];
const terms = ['conditional-expectation', 'heat-bath', 'correlation'];
const selector = id => '#wilson-public-fixture [data-pp-glossary="' + id + '"]';
const started = new Date().toISOString();
let failure = null;
try {
  const page = await browser.newPage();
  await page.setCacheEnabled(false);
  page.on('pageerror', e => errors.push(String(e)));
  await page.evaluateOnNewDocument(() => { localStorage.setItem('physproof_welcome_dismissed', '1'); localStorage.setItem('theme', 'light'); });
  await page.setRequestInterception(true);
  page.on('request', r => {
    const u = new URL(r.url());
    if (!['GET', 'HEAD'].includes(r.method())) {
      // EVERY non-read request stays blocked, including the diagnostic-confirmed provider class.
      const aborted = r.abort();
      let initiators = [];
      try { initiators = rawInitiatorURLs(r.initiator()); } catch { interceptionErrors.push('initiator-unavailable'); }
      blocked.push({kind:'non-read-method', method:r.method(), origin:u.origin, path:u.pathname,
        resourceType:r.resourceType(), initiator_urls:initiators.map(cleanURL),
        known_cloudflare_jsd:knownBlockedJSD(r.method(),u,r.resourceType(),initiators), aborted:true});
      void aborted.catch(() => interceptionErrors.push('abort-failed'));
      return;
    }
    if (u.origin !== base && !['data:', 'blob:'].includes(u.protocol)) {
      blocked.push({kind:'external-asset', type:r.resourceType(), origin:u.origin});
      if (r.resourceType() === 'script') return r.respond({contentType:'application/javascript', body:''});
      if (r.resourceType() === 'stylesheet') return r.respond({contentType:'text/css', body:''});
      return r.abort();
    }
    return r.continue();
  });
  async function load() {
    // Bind the actual script executed by this browser, before interacting.
    const scriptResponse = page.waitForResponse(r => r.url() === base + '/glossary-tooltips.js'
      && r.request().resourceType() === 'script');
    const response = await page.goto(base + '/glossary', {waitUntil:'domcontentloaded'});
    assert.equal(response.status(), 200);
    const body = await response.buffer();
    const comparison = verifyHTML(body,response.headers(),'load-'+sources.filter(s=>s.route==='/glossary').length);
    sources.push({route:'/glossary', status:200, sha256:hash(body), actual_browser_http:true, comparison});
    const script = await scriptResponse; assert.equal(script.status(), 200);
    const runtimeBody = await script.buffer(); assert.equal(hash(runtimeBody), expected.get('/glossary-tooltips.js'));
    sources.push({route:'/glossary-tooltips.js', status:200, sha256:hash(runtimeBody), actual_browser_http:true});
    await page.waitForFunction(() => window.PPGlossary?.pending === 0);
  }
  async function fixture() {
    await page.evaluate(() => {
      document.querySelector('#wilson-public-fixture')?.remove();
      const p = document.createElement('p'); p.id = 'wilson-public-fixture';
      p.textContent = 'Conditional expectation, heat-bath and covariances are terms in this browser-only test.';
      p.style.cssText = 'position:fixed;top:8px;left:8px;right:8px;background:white;color:black;padding:18px;z-index:10000';
      document.body.append(p); window.PPGlossary.annotate(p);
    });
    await page.waitForFunction(() => document.querySelectorAll('#wilson-public-fixture [data-pp-glossary]').length === 3);
    assert.deepEqual(await page.$$eval('#wilson-public-fixture [data-pp-glossary]', ns => ns.map(n => n.dataset.ppGlossary)), terms);
  }
  async function popup(id) {
    await page.waitForSelector('#pp-glossary-popup:not([hidden])');
    const text = await page.$eval('#pp-glossary-definition', n => n.textContent);
    if (id === 'conditional-expectation') { assert.match(text,/unique up to equality almost everywhere/); assert.match(text,/mixing or a spectral gap/); }
    if (id === 'heat-bath') { assert.match(text,/randomly updated equilibrium sample/); assert.match(text,/configuration space is continuous/); assert.match(text,/At nonzero coupling plain Haar replacement is not generally/); }
    if (id === 'correlation') { assert.match(text,/finite second moments/); assert.match(text,/when both are nonzero/); }
    assert.equal(await page.$eval('#pp-glossary-full', n => n.getAttribute('href')), '/glossary#' + id);
  }
  async function fullEntry(id, touch) {
    if (touch) await page.tap('#pp-glossary-full'); else await page.keyboard.press('Enter');
    await page.waitForFunction(id => location.hash === '#' + id && !!document.getElementById(id)
      && !document.getElementById(id).closest('[data-entry]').hidden, {}, id);
    await page.evaluate(() => document.querySelector('#wilson-public-fixture')?.remove());
    assert.ok((await page.$eval('[data-entry="' + id + '"]', n => n.textContent)).length > 100);
  }
  await page.setViewport({width:1280,height:940}); await load();
  for (const id of terms) assert.ok(await page.$('[data-entry="' + id + '"]'));
  await page.type('#glossary-search','conditional expectation');
  await page.waitForFunction(() => !document.querySelector('[data-entry="conditional-expectation"]').hidden);
  await page.click('#glossary-search-clear');
  for (const id of terms) {
    await fixture(); await page.hover(selector(id)); await popup(id);
    await page.keyboard.press('Escape'); assert.equal(await page.$eval('#pp-glossary-popup', n => n.hidden), true);
    await page.mouse.move(1270,930); await page.focus(selector(id)); await popup(id);
    await page.keyboard.press('Tab'); assert.equal(await page.evaluate(() => document.activeElement.id),'pp-glossary-close');
    await page.keyboard.press('Tab'); assert.equal(await page.evaluate(() => document.activeElement.id),'pp-glossary-full');
    await page.screenshot({path:path.join(output, id + '-desktop-popup.png')});
    await fullEntry(id, false);
    results.push({id, mode:'desktop', hover:true, focus:true, escape:true, keyboard_full_entry:true, bounded_scope_text:true});
  }
  await page.setViewport({width:390,height:844,isMobile:true,hasTouch:true,deviceScaleFactor:1}); await load();
  for (const id of terms) {
    await fixture(); await page.tap(selector(id)); await popup(id);
    assert.ok(await page.$eval('#pp-glossary-popup', n => {const r=n.getBoundingClientRect();return r.left>=0&&r.right<=innerWidth&&r.top>=0&&r.bottom<=innerHeight;}));
    await page.screenshot({path:path.join(output, id + '-mobile-popup.png')});
    await fullEntry(id, true);
    results.push({id, mode:'390px-touch', tap:true, popup_within_viewport:true, touch_full_entry:true, bounded_scope_text:true});
  }
  // Direct public GET binds the actual loader as well as the loaded document.
  const runtime = await fetch(base + '/glossary-tooltips.js', {headers:{'Cache-Control':'no-cache'}});
  assert.equal(runtime.status,200); const js = Buffer.from(await runtime.arrayBuffer());
  assert.equal(hash(js),expected.get('/glossary-tooltips.js'));
  sources.push({route:'/glossary-tooltips.js', status:200, sha256:hash(js), actual_node_http:true});
  assert.deepEqual(errors,[]); assert.deepEqual(interceptionErrors,[]);
  assert.ok(!blocked.some(r => r.kind === 'non-read-method' && !r.known_cloudflare_jsd), 'Unknown non-read request remains forbidden');
  assert.equal(hash(fs.readFileSync(diagnosticPath)),diagnosticSHA);
  assert.equal(hash(fs.readFileSync(diagnosticScriptPath)),diagnosticScriptSHA);
  assert.equal(hash(fs.readFileSync(path.join(R,'s951-public-byte-readback-v2.json'))),hash(priorRaw));
  assert.equal(hash(fs.readFileSync(curlTransportPath)),prior.transport_verifier_sha256);
  assert.equal(hash(fs.readFileSync(transportPath)),browserTransportSHA);
} catch (e) { failure = String(e.stack || e); }
finally {
  await browser.close();
  const screenshots = Object.fromEntries(fs.readdirSync(output).filter(n=>n.endsWith('.png')).map(n=>[n,hash(fs.readFileSync(path.join(output,n)))]));
  fs.writeFileSync(path.join(output,'interaction-receipt.json'),JSON.stringify({started_at:started,finished_at:new Date().toISOString(),
    verdict:failure?'FAIL':'PASS', failure, publication_session:951, public_source_commit:prior.source_commit,
    prior_byte_readback_sha256:hash(priorRaw), curl_transport_verifier_sha256:prior.transport_verifier_sha256, browser_transport_verifier_sha256:browserTransportSHA, actual_http_sources:sources, interactions:results, screenshots, page_errors:errors,
    blocked_requests:blocked, interception_errors:interceptionErrors, non_read_diagnostic_sha256:diagnosticSHA, non_read_diagnostic_script_sha256:diagnosticScriptSHA,
    non_read_policy:'Every non-GET/HEAD request aborted. Only a same-origin xhr POST to the exact JSD oneshot prefix with a nonempty safe suffix and exactly the known JSD-script initiator is classified as expected provider traffic; any unknown non-read request fails.', scope:'Actual public glossary HTML and runtime; browser-only trigger sentence with plural covariances. No product response fixtures or KV substitutions. HTML raw mismatch is permitted only for the complete pinned Cloudflare JSD and/or exact observed beacon, each at most once in either order, with JSD request-ray binding and0..2-second Date lag; all underlying Worker bytes must match. Its external challenge script is not audited. Every non-read request remains aborted; only the diagnostic-confirmed JSD request class is allowed in the blocked-request report, not sent. External assets blocked; no external CDN availability claim. Public files/server state unmodified.'},null,2)+'\n',{flag:'wx'});
}
if(failure)throw new Error(failure);
console.log('PASS: public glossary/runtime; conditional expectation, heat-bath, covariances matching; desktop hover/focus/Escape/full entry and 390px touch/full entry. Browser-only trigger fixture and blocked third-party assets disclosed.');

const puppeteer = require('puppeteer');

(async () => {
  const browser = await puppeteer.launch({
    headless: true,
    args: ['--no-sandbox', '--use-gl=swiftshader']
  });
  const page = await browser.newPage();

  const cspViolations = [];
  const beaconRequests = [];
  const beaconResponses = [];

  // Catch CSP violations via console — only flag the ones that mention the beacon host.
  // Unrelated CSP violations (e.g., KaTeX fonts) aren't part of this test's scope.
  const isBeaconCspViolation = (t) => {
    const low = t.toLowerCase();
    const mentionsCsp = low.includes('content security policy') || low.includes('refused to');
    const mentionsBeacon = low.includes('cloudflareinsights.com') || low.includes('/cdn-cgi/rum');
    return mentionsCsp && mentionsBeacon;
  };
  page.on('console', msg => {
    if (isBeaconCspViolation(msg.text())) cspViolations.push(msg.text());
  });
  page.on('pageerror', e => {
    if (isBeaconCspViolation(e.message)) cspViolations.push(e.message);
  });

  // Track beacon traffic
  page.on('request', req => {
    const u = req.url();
    if (u.includes('cloudflareinsights.com') || u.includes('/cdn-cgi/rum')) {
      beaconRequests.push({ url: u, method: req.method() });
    }
  });
  page.on('requestfailed', req => {
    const u = req.url();
    if (u.includes('cloudflareinsights.com') || u.includes('/cdn-cgi/rum')) {
      beaconResponses.push({ url: u, status: 'FAILED', failure: req.failure()?.errorText });
    }
  });
  page.on('response', async (resp) => {
    const u = resp.url();
    if (u.includes('cloudflareinsights.com') || u.includes('/cdn-cgi/rum')) {
      beaconResponses.push({ url: u, status: resp.status(), method: resp.request().method() });
    }
  });

  console.log('Loading https://physproof.thisness.us/ ...');
  await page.goto('https://physproof.thisness.us/', { waitUntil: 'networkidle0', timeout: 30000 });
  // Give beacon extra time to fire (it uses requestIdleCallback)
  await new Promise(r => setTimeout(r, 5000));

  console.log('\n=== Beacon Requests ===');
  beaconRequests.forEach(r => console.log(`  ${r.method} ${r.url}`));

  console.log('\n=== Beacon Responses ===');
  beaconResponses.forEach(r => console.log(`  ${r.method || '?'} ${r.status} ${r.url}`));

  console.log('\n=== CSP Violations ===');
  if (cspViolations.length === 0) console.log('  (none)');
  cspViolations.forEach(v => console.log(`  ${v}`));

  const postRequests = beaconResponses.filter(r => (r.method === 'POST') && typeof r.status === 'number' && r.status >= 200 && r.status < 300);
  const anyFailed = beaconResponses.some(r => r.status === 'FAILED') || cspViolations.length > 0;

  console.log('\n=== VERDICT ===');
  if (postRequests.length > 0 && !anyFailed) {
    console.log('  PASS: beacon POST(s) succeeded, no CSP violations.');
    console.log(`  Recorded ${postRequests.length} successful telemetry POST(s).`);
  } else {
    console.log('  FAIL: beacon did not POST successfully.');
    console.log(`    successful POSTs: ${postRequests.length}`);
    console.log(`    any failed: ${anyFailed}`);
  }

  await browser.close();
  process.exit(postRequests.length > 0 && !anyFailed ? 0 : 1);
})();

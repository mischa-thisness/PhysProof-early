#!/usr/bin/env node
// Real dashboard UI with original 913–915 journals/heartbeats and controlled
// activity fixtures. The fixtures test joins; they are never published records.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawn, execFileSync } = require('node:child_process');
const puppeteer = require('puppeteer');
const root = path.resolve(__dirname, '..');
const port = process.env.CONTINUITY_TEST_PORT || '18791';
const base = 'http://localhost:' + port;
const shots = process.env.CONTINUITY_SCREENSHOT_DIR || '/tmp/physproof-session-continuity';
fs.mkdirSync(shots, { recursive: true });
const reportFile = path.join(root, '.session-continuity.json');
const fallbackReport = path.join(shots, 'continuity-report.json');
if (!fs.existsSync(reportFile)) execFileSync('python3', ['scripts/build-session-continuity.py', '--output', fallbackReport], { cwd: root });
const report = JSON.parse(fs.readFileSync(fs.existsSync(reportFile) ? reportFile : fallbackReport, 'utf8'));
const capsuleOnly = process.env.CONTINUITY_CAPSULE_ONLY === '1';
if (capsuleOnly) {
  const original = report.sessions['914'];
  const geometry = { ...original, id: 'fixture-geometry', author: 'Geometry author',
    investigation_id: 'fixture-geometry', investigation_ids: [], title: 'Derivative account',
    outcome: 'The derivative is verified.', conflict: false, evidence_valid: true };
  const tooling = { ...original, id: 'fixture-tooling', author: 'Tooling author',
    investigation_id: 'fixture-tooling', investigation_ids: [], title: 'Tooling account',
    outcome: 'The independent tooling check passed.', conflict: false, evidence_valid: true };
  report.sessions['914'] = { ...tooling, records: [geometry, tooling], conflict: false };
}
// Test the existing rich source viewer using an actual source file.
const sourceAccounts = report.sessions['914'].records?.length ? report.sessions['914'].records : [report.sessions['914']];
for (const account of sourceAccounts) account.evidence = account.evidence.concat({ label: 'Formal source (test link)', path: 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean' });
report.followups.push({ id: 'fixture-prefixed-hb-678', session_id: '968', author: 'Fixture', recorded_at: '2026-10-18T00:00:00Z', subject: { kind: 'heartbeat', id: 'heartbeat-678' }, status: 'revised', summary: 'Prefixed heartbeat-678 subject matched.', match_status: 'unresolved', evidence_valid: true, evidence: [{ label: 'Source', path: 'PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean' }] });
const allHeartbeats = JSON.parse(execFileSync('python3', ['scripts/extract-heartbeats.py', '--json'], { cwd: root, maxBuffer: 20 * 1024 * 1024 }));
const heartbeats = { ...allHeartbeats, entries: allHeartbeats.entries.filter(e => ['913', '914', '915'].includes(e.session)) };
const sessions = ['913', '914', '915'].map(id => ({ id, goal: 'Original session ' + id, timestamp: '2026-10-04T12:00:00Z',
  markdown: fs.readFileSync(path.join(root, 'JOURNAL/session-' + id + '.md'), 'utf8'),
  svg: fs.existsSync(path.join(root, 'JOURNAL/session-' + id + '.svg')) ? fs.readFileSync(path.join(root, 'JOURNAL/session-' + id + '.svg'), 'utf8') : '' }));
const events = [
  { event_id: 'test-913', session_id: '913', investigation_id: 'stone-correspondence', agent: 'Fixture', type: 'insight', target: 'Stone', message: 'Uniqueness is established.', timestamp: '2026-10-03T15:00:00Z' },
  { event_id: 'test-other', session_id: '912', agent: 'Fixture', type: 'insight', target: 'Stone', message: 'An unrelated session on the same target.', timestamp: '2026-10-03T16:00:00Z' },
  { event_id: 'test-914', session_id: '914', investigation_id: 'stone-correspondence', agent: 'Fixture', type: 'proved', target: 'Stone', message: 'The full generator is identified.', timestamp: '2026-10-04T12:00:00Z' },
  { type: 'session_start', target: 'session_915', timestamp: '2026-10-04T13:00:00Z' },
  { type: 'stuck', target: 'journal_quality', message: 'Original editorial warning: legacy score 93. || A missing label in the notebook.', analogy: 'A missing label in the notebook.', analogy_conf: 85, timestamp: '2026-10-04T13:10:00Z' },
  { event_id: 'test-build-915', session_id: '915', type: 'build', target: 'dashboard', message: 'Controlled build receipt', timestamp: '2026-10-04T13:20:00Z' },
  { event_id: 'test-915', session_id: '915', investigation_id: 'stone-correspondence', type: 'milestone', target: 'Stone', message: 'The changes are visible in the observatory.', timestamp: '2026-10-04T13:30:00Z' },
  { type: 'session_end', target: 'session_915', timestamp: '2026-10-04T14:00:00Z' }
];
const state = { state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, sessions, events, lastSync: 'fixture', sessionsSig: 'fixture' };
let mode = 'normal', worker, browser, page, reportCalls = 0;
const errors = [];
async function ready() {
  for (let i = 0; i < 60; i++) { try { if ((await fetch(base + '/live')).ok) return; } catch {} await new Promise(r => setTimeout(r, 500)); }
  throw new Error('Worker not ready');
}
async function settled() {
  await page.waitForFunction(() => typeof SC !== 'undefined' && SC.phase === 'ready' && document.querySelector('.sc-live'));
  await page.waitForFunction(() => document.querySelectorAll('#hb-scroll .hb-card').length || document.querySelector('#hb-scroll .sc-panel-empty'));
}
async function selectScope(session, investigation = '', reader = false) {
  await page.evaluate((session, investigation, reader) => scNavigate(session, investigation, reader ? 'journals' : window._mobileSubView, reader), session, investigation, reader);
  await settled();
}
async function main() {
  try {
    // Wrangler serves dist/index.js. Build this checkout first so the test
    // cannot accidentally exercise an older ignored bundle after integration.
    execFileSync(process.execPath, ['esbuild.config.mjs'], { cwd: path.join(root, 'dashboard'), stdio: 'pipe' });
    worker = spawn(process.execPath, [path.join(root, 'dashboard/node_modules/wrangler/bin/wrangler.js'), 'dev', '--port', port], { cwd: path.join(root, 'dashboard'), stdio: 'ignore', detached: true });
    await ready();
    const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
    const config = puppeteer.default.configuration;
    if (!config.executablePath && config.defaultBrowser === 'chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) launch.executablePath = puppeteer.executablePath('chrome');
    browser = await puppeteer.launch(launch); page = await browser.newPage();
    page.on('pageerror', e => errors.push(e.stack || e.message));
    await page.setViewport({ width: 1440, height: 1000 });
    await page.setRequestInterception(true);
    page.on('request', async req => {
      try {
        const u = new URL(req.url());
        const json = body => req.respond({ contentType: 'application/json', body: JSON.stringify(body) });
        if (u.origin !== new URL(base).origin && !['data:', 'blob:'].includes(u.protocol)) {
          if (u.pathname.includes('shiki')) return req.abort();
          if (req.resourceType() === 'script') return req.respond({ contentType: 'application/javascript', body: '' });
          if (req.resourceType() === 'stylesheet') return req.respond({ contentType: 'text/css', body: '' });
          return req.abort();
        }
        if (u.pathname === '/api/state') return json(state);
        if (u.pathname === '/api/session-continuity') {
          reportCalls++;
          if (mode === 'failed') return req.respond({ status: 503, contentType: 'application/json', body: '{}' });
          if (mode === 'legacy') return json({ schema_version: 1, sessions: {}, investigations: [], events: [], followups: [], decisions: [], warnings: [] });
          return json(report);
        }
        if (u.pathname === '/api/heartbeats') return json(heartbeats);
        if (u.pathname === '/api/sessions') return json({ sessions: sessions.map(({ id, goal }) => ({ id, goal })) });
        if (u.pathname.startsWith('/api/session/')) return json({ session: sessions.find(s => s.id === u.pathname.split('/').pop()) });
        if (u.pathname === '/api/file') {
          const file = u.searchParams.get('path');
          if (!file || !/^PhysProof\/[A-Za-z0-9_/]+\.lean$/.test(file)) throw new Error('Unexpected source path');
          return req.respond({ contentType: 'text/plain', body: fs.readFileSync(path.join(root, file), 'utf8') });
        }
        if (u.pathname === '/api/decl-index') return req.respond({ status: fs.existsSync(path.join(root, '.decl-index.json')) ? 200 : 503, contentType: 'application/json', body: fs.existsSync(path.join(root, '.decl-index.json')) ? fs.readFileSync(path.join(root, '.decl-index.json'), 'utf8') : '{}' });
        if (u.pathname.startsWith('/api/')) return json({});
        return req.continue();
      } catch (error) { errors.push('request: ' + error.message); if (!req.isInterceptResolutionHandled()) await req.abort(); }
    });
    await page.goto(base + '/live?session=914&panel=journals', { waitUntil: 'domcontentloaded' });
    await settled();
    assert.ok(await page.$$eval('#hb-scroll .hb-card', es => es.length > 0), 'cold load renders actual heartbeat cards');
    assert.ok(await page.$eval('#host-status-slot', e => e.parentElement.classList.contains('live-status-bar')), 'telemetry has its own full-width Live row');
    assert.equal(await page.$('#header #host-status-slot'), null, 'shared header contains no telemetry');
    assert.equal(await page.$('#session-continuity-controls'), null, 'removed record toolbar does not return on deep links');
    assert.equal(await page.$('.live-narrative-banner'), null, 'Pulse is consolidated into the masthead');
    assert.ok(await page.$('#header #progress-summary a[href="/progress"]'), 'Progress is in the masthead');
    assert.ok(await page.$('#header #roadmap-summary a[href="/roadmap"]'), 'Roadmap remains reachable beside Progress');
    assert.equal(await page.$('.live-status-bar #progress-summary'), null, 'Progress has no duplicate below the header');
    assert.equal(await page.$('.journal-meta [data-focus-sess]'), null, 'ambiguous journal focus pill stays removed');
    assert.equal(await page.$('.sc-live button[title*="Artwork Gallery"]'), null, 'Live panel gallery buttons stay removed');
    assert.equal(await page.$('.journal-header .journal-limits'), null, 'journal header omits account usage limits');
    const extraLinks = await page.$$eval('#nav-more-popover .more-section:not(.more-section-actions) a', es => es.map(e => e.getAttribute('href')));
    for (const href of ['/papers','/progress','/atlas','/glossary','/paper-manifests']) assert.ok(!extraLinks.includes(href), 'Explore excludes primary/gallery destination '+href);
    await page.setViewport({width:320,height:900});
    await page.locator('#tab-more-toggle').click();
    for (const href of ['/papers','/progress','/atlas']) assert.ok(await page.$eval('#tab-more-menu a[href="'+href+'"]', e => e.getBoundingClientRect().height > 0), 'phone retains primary route '+href);
    for (const key of ['analytics','privacy']) assert.ok(await page.$eval('#tab-more-menu [data-essay="'+key+'"]', e => e.getBoundingClientRect().height > 0), 'phone retains hidden footer utility '+key);
    await page.locator('#tab-more-toggle').click();
    await page.setViewport({width:1440,height:1000});
    if (capsuleOnly) {
      assert.equal(await page.$$eval('.sc-authored-account', es => es.length), 2);
      const accounts = await page.$eval('.sc-session-capsule', e => e.innerText);
      for (const text of ['Geometry author', 'Tooling author', 'The derivative is verified.',
        'The independent tooling check passed.', 'fixture-geometry', 'fixture-tooling']) assert.ok(accounts.includes(text), text);
      assert.ok(!accounts.includes('Conflicting capsule records'));
      assert.ok(!await page.$eval('#sc-current', e => e.innerText.includes('independent tooling check')), 'context must not choose the latest capsule author');
      await selectScope('', 'fixture-geometry');
      assert.match(await page.$eval('#sc-current', e => e.innerText), /The derivative is verified/);
      assert.ok(!await page.$eval('#sc-current', e => e.innerText.includes('independent tooling check')));
      await selectScope('', 'fixture-tooling');
      assert.match(await page.$eval('#sc-current', e => e.innerText), /The independent tooling check passed/);
      assert.deepEqual(errors, [], 'shared accounts have no uncaught browser errors');
      await page.screenshot({ path: path.join(shots, 'shared-capsules.png') });
      console.log('PASS shared capsule browser: both authored accounts visible, no latest-author winner, each scope selects its finding');
      return;
    }
    assert.equal(new URL(page.url()).searchParams.get('session'), '914', 'startup preserves the deep link');
    assert.deepEqual(await page.$$eval('.journal-entry', es => es.map(e => e.id)), ['je-914']);
    assert.ok((await page.$$eval('#event-list [data-sc-event-session]', es => es.map(e => e.dataset.scEventSession))).every(s => s === '914'));
    assert.ok((await page.$$eval('#hb-scroll .hb-card', es => es.map(e => e.dataset.scHeartbeatSession))).every(s => s === '914'));
    assert.match(await page.$eval('.sc-session-capsule', e => e.innerText), /Stone|domain|generator/i);
    // Frame layout: the Context frame is a grid cell, never a banner that squeezes the others.
    const frames = () => page.evaluate(() => {
      const box = s => { const e = document.querySelector('.main > ' + s); if (!e) return null; const b = e.getBoundingClientRect(); return { top: Math.round(b.top), left: Math.round(b.left), bottom: Math.round(b.bottom), w: Math.round(b.width), h: Math.round(b.height), display: getComputedStyle(e).display }; };
      return { mainBox: (() => { const b = document.querySelector('.main').getBoundingClientRect(); return { top: Math.round(b.top), h: Math.round(b.height) }; })(), selection: Math.round(document.querySelector('.sc-selection')?.getBoundingClientRect().height || 0), context: box('.sc-context'), journal: box('.journal-panel'), feed: box('.feed'), heartbeats: box('.heartbeats-panel') };
    });
    for (const [width, height] of [[1440, 1000], [1280, 720], [1920, 1080]]) {
      await page.setViewport({ width, height });
      const f = await frames();
      assert.ok(f.selection <= 56, `deep-link selection stays compact at ${width}x${height}: ${f.selection}px`);
      assert.ok(f.journal.left < f.feed.left && f.feed.left < f.context.left, `three columns at ${width}x${height}: ${JSON.stringify(f)}`);
      assert.equal(f.context.left, f.heartbeats.left, 'Context sits over Heartbeats in the third column');
      assert.ok(f.heartbeats.top >= f.context.bottom, 'Heartbeats below Context');
      assert.ok(f.journal.h >= f.mainBox.h - 2 && f.feed.h >= f.mainBox.h - 2, `journal and activity span the full height at ${width}x${height}: ${JSON.stringify(f)}`);
      assert.ok(f.context.h <= f.mainBox.h * 0.5 + 2, `Context is capped at half the height: ${JSON.stringify(f)}`);
      assert.ok(f.heartbeats.h >= f.mainBox.h * 0.4, `Heartbeats keeps at least 40%: ${JSON.stringify(f)}`);
    }
    await page.setViewport({ width: 1100, height: 800 });
    {
      const f = await frames();
      assert.ok(f.journal.left === f.heartbeats.left && f.context.left === f.feed.left && f.journal.left < f.context.left, `quadrants at 1100x800: ${JSON.stringify(f)}`);
      assert.ok(f.heartbeats.top > f.journal.bottom - 2 && f.feed.top > f.context.bottom - 2, 'Journal over Heartbeats, Context over Recorded activity');
      assert.ok(f.feed.h >= 200 && f.journal.h >= 200 && f.heartbeats.h >= 120, `no frame squeezed at 1100x800: ${JSON.stringify(f)}`);
      assert.equal(await page.$eval('#stats-toggle-btn', e => e.getAttribute('aria-expanded')), 'false', 'narrow Live header starts compact');
      assert.ok(await page.$eval('#stats-inline', e => e.getBoundingClientRect().height <= 65), 'collapsed metrics use at most two lines');
      await page.click('#stats-toggle-btn');
      assert.equal(await page.$eval('#stats-toggle-btn', e => e.getAttribute('aria-expanded')), 'true');
      assert.notEqual(await page.$eval('.pp-stats-extra', e => getComputedStyle(e).display), 'none', 'all statistics remain available');
      await page.click('#stats-toggle-btn');
      assert.equal(await page.$eval('#stats-toggle-btn', e => e.getAttribute('aria-expanded')), 'false');
      await page.screenshot({ path: path.join(shots, 'narrow-live-header.png') });
    }
    await page.setViewport({ width: 1440, height: 1000 });
    const openHeartbeats = (await frames()).heartbeats.h;
    await page.click('#sc-context-toggle');
    assert.equal(await page.$eval('#sc-context-body', e => e.hidden), true, 'Context collapses');
    assert.equal(await page.$eval('#sc-context-toggle', e => e.getAttribute('aria-expanded')), 'false');
    assert.ok((await frames()).heartbeats.h > openHeartbeats, 'collapsing Context gives Heartbeats the room');
    await page.focus('#sc-context-toggle'); await page.keyboard.press('Enter');
    assert.equal(await page.$eval('#sc-context-body', e => e.hidden), false, 'keyboard reopens Context');
    assert.equal(await page.$eval('.sc-journal-technical', e => e.open), false);
    await page.click('[data-sc-source]');
    await page.waitForFunction(() => document.querySelector('#lean-file-body')?.innerText.includes('stones_theorem_unconditional'));
    await page.keyboard.press('Escape');
    assert.equal(new URL(page.url()).searchParams.get('session'), '914', 'closing source preserves the selected session');
    await page.focus('.sc-journal-technical summary'); await page.keyboard.press('Enter');
    assert.equal(await page.$eval('.sc-journal-technical', e => e.open), true, 'keyboard opens the actual record');
    assert.match(await page.$eval('.sc-technical-body', e => e.innerText), /What we proved/);
    assert.ok(!await page.$eval('.sc-journal-reader', e => e.innerText.includes('sorrys_proved:')));
    await selectScope('915');
    assert.equal(new URL(page.url()).searchParams.get('session'), '915');
    assert.deepEqual(await page.$$eval('.journal-entry', es => es.map(e => e.id)), ['je-915']);
    assert.equal(await page.$eval('.journal-goal-short', e => e.textContent), report.sessions['915'].title, 'collapsed journal header uses the authored title instead of a truncated goal');
    const warning = await page.$eval('#event-list', e => e.innerText);
    assert.match(warning, /Original editorial warning: legacy score 93/);
    assert.match(warning, /Resolved/); assert.match(warning, /Follow-up recorded/);
    assert.equal((warning.match(/A missing label in the notebook\./g) || []).length, 1, 'one analogy in the actual card');
    const heartbeatText = await page.$eval('#hb-scroll', e => e.innerText);
    assert.match(heartbeatText, /yesterday/i); assert.match(heartbeatText, /Date correction/);
    assert.match(heartbeatText, /Prefixed heartbeat-678 subject matched/);
    assert.match(await page.$eval('#sc-current', e => e.innerText), /worker state unknown/);
    await page.goBack(); await page.waitForFunction(() => SC.session === '914' && document.querySelector('#je-914'));
    assert.equal(await page.$eval('.sc-journal-technical', e => e.open), true, 'history preserves expanded reading state');
    await page.goForward(); await page.waitForFunction(() => SC.session === '915' && document.querySelector('#je-915'));
    await selectScope('', 'stone-correspondence');
    assert.equal(await page.evaluate(() => SC.session), '');
    assert.equal(await page.$$eval('[data-sc-investigation="stone-correspondence"]', es => es.length), 1);
    assert.ok(!await page.$eval('#event-list', e => e.innerText.includes('An unrelated session')));
    await page.click('.sc-investigation-events summary');
    assert.match(await page.$eval('#event-list', e => e.innerText), /Uniqueness is established/);
    await selectScope('915');
    await page.click('[data-lens="build"]');
    assert.match(await page.$eval('#event-list', e => e.innerText), /Controlled build receipt/);
    assert.ok(!await page.$eval('#event-list', e => e.innerText.includes('Original editorial warning')));
    await page.click('[data-lens="cognition"]');
    assert.match(await page.$eval('#event-list', e => e.innerText), /Original editorial warning/);
    await selectScope('915', '', true);
    assert.ok(await page.$('.sc-reader-focus'), 'reader deep links still select journal reading mode');
    assert.equal(await page.$eval('.feed', e => getComputedStyle(e).display), 'none');
    assert.equal(await page.$('.main > .sc-context'), null, 'reader focus keeps context in its disclosure, not a frame');
    assert.equal(new URL(page.url()).searchParams.get('reader'), '1');
    await page.click('.sc-journal-technical summary');
    const typography = await page.$eval('.sc-technical-body', e => ({ prose: getComputedStyle(e.querySelector('p')).fontFamily, code: getComputedStyle(e.querySelector('code')).fontFamily }));
    assert.match(typography.prose, /Source Sans 3/); assert.match(typography.code, /Mono|monospace/);
    for (const width of [320, 390, 1440]) for (const theme of ['dark', 'light']) {
      await page.setViewport({ width, height: width < 600 ? 900 : 1000 });
      await page.evaluate(theme => document.documentElement.setAttribute('data-theme', theme), theme);
      await page.$eval('#content', e => { e.scrollTop = 0; });
      const context = '.sc-reader-context > summary';
      await page.locator(context).click();
      const dims = await page.$eval('.sc-live', e => ({ width: e.clientWidth, scroll: e.scrollWidth, right: e.getBoundingClientRect().right }));
      assert.ok(dims.scroll <= dims.width + 1 && dims.right <= width + 1, `overflow at ${width}/${theme}: ${JSON.stringify(dims)}`);
      assert.ok(await page.$eval('[data-sc-reset]', e => e.getBoundingClientRect().height > 0), 'reader keeps a visible route back to all activity');
      assert.ok(await page.$eval('.sc-reader-context', e => e.innerText.includes('Continuity snapshot')), 'reader retains context and record notes');
      await page.locator(context).click();
      await page.screenshot({ path: path.join(shots, `reader-${width}-${theme}.png`) });
    }
    await page.setViewport({ width: 320, height: 900 });
    await selectScope('913', '', true);
    assert.equal(await page.$eval('.sc-journal-reader', e => e.dataset.scSession), '913', 'phone selection changes real content');
    await page.locator('[data-sc-reset]').click();
    assert.equal(new URL(page.url()).searchParams.get('reader'), null, 'visible reset exits reader mode');
    await selectScope('913');
    await page.locator('[data-nav="heartbeats"]').click();
    assert.equal(new URL(page.url()).searchParams.get('panel'), 'heartbeats');
    assert.ok(await page.$eval('.heartbeats-panel', e => getComputedStyle(e).display !== 'none'));
    assert.ok((await page.$$eval('#hb-scroll .hb-card', es => es.map(e => e.dataset.scHeartbeatSession))).every(s => s === '913'));
    await page.emulateMediaFeatures([{ name: 'prefers-reduced-motion', value: 'reduce' }]);
    await page.waitForFunction(() => {
      const live = document.querySelector('.sc-live');
      return live && getComputedStyle(live).animationName === 'none';
    });
    assert.equal(await page.$eval('.sc-live', e => getComputedStyle(e).animationName), 'none');
    await page.setViewport({ width: 1440, height: 1000 });
    await selectScope('915');
    mode = 'failed'; await page.evaluate(() => scEnsureContinuity(true));
    await page.waitForFunction(() => document.querySelector('#sc-continuity-notice')?.innerText.includes('previous snapshot'));
    assert.ok(await page.$('.journal-entry'), 'failed report does not erase journal access');
    mode = 'legacy'; await page.locator('#sc-refresh').click();
    await page.waitForFunction(() => document.querySelector('.sc-session-capsule')?.innerText.includes('No authored reader capsule'));
    assert.match(await page.$eval('.sc-technical-body', e => e.innerText), /What we advanced/);
    mode = 'normal'; await page.evaluate(() => scEnsureContinuity(true)); await settled();
    assert.ok(reportCalls < 12, 'no recursive fetch storm');
    assert.deepEqual(errors, [], 'no uncaught browser errors');
    console.log('PASS session continuity browser: direct link, three coordinated collections, history, linked investigations, original warnings/heartbeat + dated followup, lenses, reader focus, keyboard, 320/390/1440 dark/light, reduced motion, failed/legacy records');
  } catch (error) {
    console.error('Client errors:', errors);
    if (page) { await page.screenshot({ path: path.join(shots, 'failure.png') }).catch(() => {}); console.error(await page.evaluate(() => ({ url: location.href, text: document.querySelector('#content')?.innerText.slice(0, 3500) })).catch(() => 'page unavailable')); }
    throw error;
  } finally { if (browser) await browser.close(); if (worker) { try { process.kill(-worker.pid, 'SIGTERM'); } catch {} } }
}
main().catch(error => { console.error(error); process.exitCode = 1; });

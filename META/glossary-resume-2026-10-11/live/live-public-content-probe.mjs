#!/usr/bin/env node
// Read-only public-data probe. Never substitutes API responses or installs a
// glossary runtime. Baseline allows an absent runtime; deployed requires it.
// Copied from the immutable 2026-10-10 evidence probe; output/baseline paths
// are explicit so resumed runs never overwrite prior publication receipts.
// node META/glossary-resume-2026-10-11/live/live-public-content-probe.mjs --phase deployed --output META/glossary-resume-2026-10-11/live/published-618
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url));
const arg = (name, fallback) => { const i = process.argv.indexOf(name); return i < 0 ? fallback : process.argv[i + 1]; };
const phase = arg('--phase', 'baseline');
if (!['baseline', 'deployed'].includes(phase)) throw new Error('--phase must be baseline or deployed');
const base = arg('--url', 'https://physproof.thisness.us').replace(/\/$/, '');
const out = path.resolve(arg('--output', path.join(here, 'live-public-' + phase)));
if (fs.existsSync(path.join(out, 'result.json'))) throw new Error('Existing receipt: select a new --output directory');
fs.mkdirSync(out, { recursive: true });
const sha = text => crypto.createHash('sha256').update(text).digest('hex');
const stable = value => JSON.stringify(value, (_key, val) => val && !Array.isArray(val) && typeof val === 'object'
  ? Object.fromEntries(Object.entries(val).sort(([a], [b]) => a.localeCompare(b))) : val);
const require = createRequire(import.meta.url);
const modulePath = process.env.PHYSPROOF_PLAYWRIGHT_PATH || '/home/mischa/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright';
const { chromium } = require(modulePath);
const browserPath = process.env.PHYSPROOF_CHROMIUM_PATH || [chromium.executablePath(),
  '/home/mischa/.cache/ms-playwright/chromium-1217/chrome-linux64/chrome',
  '/home/mischa/.cache/ms-playwright/chromium-1208/chrome-linux64/chrome'].find(p => fs.existsSync(p));
const result = { started_at: new Date().toISOString(), phase, base, api_mocks: false, local_runtime_injection: false,
  request_policy: 'GET and HEAD only; other browser methods aborted', api: {}, views: [], failures: [], browser_errors: [], blocked_writes: [] };
function check(condition, message) { if (!condition) result.failures.push(message); }
async function getJson(route) {
  const response = await fetch(base + route, { signal: AbortSignal.timeout(30000), headers: { 'Cache-Control': 'no-cache' } });
  const text = await response.text();
  result.api[route] = { status: response.status, bytes: Buffer.byteLength(text), sha256: sha(text), etag: response.headers.get('etag'), fetched_at: new Date().toISOString() };
  if (!response.ok) throw new Error(route + ' status ' + response.status);
  return JSON.parse(text);
}
let browser;
try {
  const [hb, continuity, sessions] = await Promise.all(['/api/heartbeats', '/api/session-continuity', '/api/sessions'].map(getJson));
  const heartbeatRows = hb.entries.map(e => ({ label: String(e.label ?? e.n), session: String(e.session_id ?? e.session ?? ''), title: e.title || '',
    body_sha256: sha(e.body_md || ''), full_sha256: sha(stable(e)) }));
  result.heartbeats = { count: hb.count, entries: hb.entries.length, generated: hb.generated, latest_label: hb.latest_label, entries_fingerprints: heartbeatRows };
  result.continuity = { generated_at: continuity.generated_at, source_revision: continuity.source_revision,
    sessions: Object.keys(continuity.sessions || {}).length, investigations: continuity.investigations.length,
    followups: continuity.followups.length, decisions: continuity.decisions.length, events: continuity.events.length,
    events_omitted: continuity.events_omitted, event_window_limit: continuity.event_window_limit, warnings: continuity.warnings,
    record_ids: Object.fromEntries(['investigations', 'followups', 'decisions', 'events'].map(k => [k, continuity[k].map(r => r.id || r.event_id)])),
    session_ids: Object.keys(continuity.sessions || {}) };
  result.journals = { count: sessions.count, entries: sessions.sessions.length, ids: sessions.sessions.map(s => String(s.id)) };
  check(hb.count === hb.entries.length && hb.count >= 749, 'Heartbeat count fell below749 or disagrees with payload');
  const baselinePath = path.resolve(arg('--baseline', path.join(here, '../../glossary-audit-2026-10-10/live-public-baseline/result.json')));
  if (phase === 'deployed' && fs.existsSync(baselinePath)) {
    const before = JSON.parse(fs.readFileSync(baselinePath, 'utf8'));
    // Legacy records reuse labels; the authored title distinguishes those entries.
    const rowKey = row => row.session + '\n' + row.label + '\n' + row.title;
    const current = new Map(heartbeatRows.map(row => [rowKey(row), row]));
    result.preservation = { baseline: path.relative(here, baselinePath), heartbeat_count_delta: hb.count - before.heartbeats.count,
      missing_heartbeats: before.heartbeats.entries_fingerprints.filter(row => !current.has(rowKey(row))),
      changed_heartbeat_bodies: before.heartbeats.entries_fingerprints.filter(row => current.has(rowKey(row)) && current.get(rowKey(row)).body_sha256 !== row.body_sha256),
      missing_journals: before.journals.ids.filter(id => !result.journals.ids.includes(id)),
      continuity_count_deltas: Object.fromEntries(['sessions', 'investigations', 'followups', 'decisions', 'events'].map(k => [k, result.continuity[k] - before.continuity[k]])),
      missing_continuity_ids: Object.fromEntries(['investigations', 'followups', 'decisions'].map(k => [k, before.continuity.record_ids[k].filter(id => !result.continuity.record_ids[k].includes(id))])) };
    for (const key of ['missing_heartbeats', 'changed_heartbeat_bodies', 'missing_journals']) check(result.preservation[key].length === 0, key + ' in public data');
    for (const [key, ids] of Object.entries(result.preservation.missing_continuity_ids)) check(ids.length === 0, 'Missing continuity ' + key);
  }
  const publishedSessions = new Set(sessions.sessions.map(entry => String(entry.id)));
  const latestPublishedHeartbeat = hb.entries.find(entry => publishedSessions.has(String(entry.session_id || entry.session)));
  const session = String(arg('--session', latestPublishedHeartbeat?.session_id || latestPublishedHeartbeat?.session || sessions.sessions.at(-1).id));
  result.selected_session = session;
  const journal = await getJson('/api/session/' + encodeURIComponent(session));
  result.selected_journal = { id: journal.session.id, goal: journal.session.goal, markdown_sha256: sha(journal.session.markdown || ''), markdown_length: (journal.session.markdown || '').length };
  browser = await chromium.launch({ executablePath: browserPath, headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage'] });
  for (const viewport of [{ width: 1440, height: 1000 }, { width: 390, height: 844 }]) {
    const mobile = viewport.width < 600;
    const context = await browser.newContext({ viewport, isMobile: mobile, hasTouch: mobile, deviceScaleFactor: 1, reducedMotion: 'reduce' });
    await context.addInitScript(() => { localStorage.setItem('physproof_welcome_dismissed', '1'); localStorage.setItem('theme', 'light'); });
    await context.route('**/*', route => {
      const request = route.request();
      if (!['GET', 'HEAD'].includes(request.method())) { result.blocked_writes.push({ method: request.method(), url: request.url() }); return route.abort(); }
      return route.continue();
    });
    const page = await context.newPage();
    page.on('pageerror', error => result.browser_errors.push(String(error)));
    for (const kind of ['journal', 'heartbeat']) {
      const panel = kind === 'journal' ? 'journals' : 'heartbeats';
      const root = kind === 'journal' ? '.sc-journal-reader' : '.hb-card-body';
      const prefix = kind + '-' + viewport.width;
      const view = { kind, viewport, url: base + '/live?session=' + encodeURIComponent(session) + '&panel=' + panel };
      result.views.push(view);
      await page.goto(view.url, { waitUntil: 'domcontentloaded', timeout: 60000 });
      await page.locator(root).first().waitFor({ state: 'attached', timeout: 45000 });
      // The real heartbeat payload arrives after the journal and initially
      // redraws the live view. Wait for both sources before interacting.
      await page.locator('.hb-card-body').first().waitFor({ state: 'attached', timeout: 45000 });
      await page.waitForLoadState('networkidle', { timeout: 20000 });
      if (kind === 'journal') {
        const details = page.locator('.sc-journal-technical').first();
        if (await details.count() && !await details.evaluate(node => node.open)) await details.locator(':scope > summary').click();
      }
      await page.evaluate(() => document.fonts.ready);
      view.runtime_present = await page.evaluate(() => !!window.PPGlossary);
      view.loader_count = await page.locator('script[src^="/glossary-tooltips.js"]').count();
      if (view.runtime_present) await page.waitForFunction(() => window.PPGlossary?.pending === 0);
      view.paragraphs = await page.locator(root + ' p').allTextContents();
      view.paragraphs_sha256 = sha(stable(view.paragraphs));
      check(view.paragraphs.some(p => p.trim()), prefix + ' has no real paragraph text');
      if (!view.runtime_present) {
        await page.screenshot({ path: path.join(out, prefix + '-baseline.png') });
        check(phase === 'baseline', prefix + ' is missing deployed glossary runtime');
        continue;
      }
      const candidates = page.locator(root + ' p [data-pp-glossary]');
      let trigger;
      for (let i = 0; i < await candidates.count(); i++) if (await candidates.nth(i).isVisible()) { trigger = candidates.nth(i); break; }
      check(!!trigger, prefix + ' has no annotated public prose term');
      if (!trigger) continue;
      view.term = await trigger.evaluate(node => ({ text: node.textContent, id: node.dataset.ppGlossary, paragraph: node.closest('p').textContent }));
      await trigger.evaluate(node => node.scrollIntoView({ behavior: 'instant', block: 'center', inline: 'nearest' }));
      if (mobile) await trigger.tap(); else await trigger.focus();
      const popup = page.locator('#pp-glossary-popup');
      await popup.waitFor({ state: 'visible' });
      view.activation = mobile ? 'tap' : 'focus';
      view.popup = await popup.evaluate(node => {
        const b = node.getBoundingClientRect(), css = getComputedStyle(node);
        return { text: node.textContent, role: node.getAttribute('role'), parent: node.parentElement.tagName,
          x: b.x, y: b.y, width: b.width, height: b.height, viewport_width: innerWidth, viewport_height: innerHeight,
          fits: b.left >= 0 && b.right <= innerWidth + 1 && b.top >= 0 && b.bottom <= innerHeight + 1,
          background: css.backgroundColor, color: css.color };
      });
      check(view.popup.fits, prefix + ' popup extends outside viewport');
      check(view.popup.text.length > 60, prefix + ' popup definition is empty or implausibly short');
      await page.screenshot({ path: path.join(out, prefix + '-popup.png') });
      if (!mobile && kind === 'heartbeat') {
        await page.keyboard.press('Escape');
        await trigger.blur();
        await trigger.hover();
        await popup.waitFor({ state: 'visible' });
        view.hover_verified = true;
      }
      if (kind === 'journal') {
        await page.locator('#pp-glossary-full').click();
        const modal = page.locator('#glossary-modal');
        await modal.waitFor({ state: 'visible' });
        const glossaryFrame = page.frameLocator('#glossary-iframe');
        await glossaryFrame.locator('#glossary-search-count').filter({ hasText: 'Selected term' }).waitFor({ state: 'attached', timeout: 45000 });
        const fullEntry = glossaryFrame.locator('[data-entry="' + view.term.id + '"]');
        await fullEntry.waitFor({ state: 'visible', timeout: 45000 });
        view.modal = await modal.evaluate(node => ({ visible: getComputedStyle(node).display !== 'none', focus_inside: node.contains(document.activeElement), text: node.textContent.slice(0,1600) }));
        view.modal.entry_id = view.term.id;
        view.modal.entry_text = await fullEntry.innerText();
        check(view.modal.entry_text.length > 80, prefix + ' full-entry frame has no substantive definition');
        check(view.modal.focus_inside, prefix + ' full-entry modal did not receive focus');
        check(await popup.isHidden(), prefix + ' popup remained open over modal');
        await page.screenshot({ path: path.join(out, prefix + '-modal.png') });
        await page.keyboard.press('Escape');
        view.modal.focus_returned = await trigger.evaluate(node => document.activeElement === node);
        check(view.modal.focus_returned, prefix + ' modal failed to restore original term focus');
      }
      await page.keyboard.press('Escape');
    }
    await context.close();
  }
} catch (error) { result.failures.push(String(error.stack || error)); }
finally {
  if (browser) await browser.close();
  result.finished_at = new Date().toISOString();
  result.status = result.failures.length ? 'FAIL' : phase === 'baseline' ? 'BASELINE_CAPTURED' : 'PASS';
  fs.writeFileSync(path.join(out, 'result.json'), JSON.stringify(result, null, 2) + '\n');
  console.log(JSON.stringify({ status: result.status, phase, heartbeats: result.heartbeats?.count, continuity: result.continuity && Object.fromEntries(['sessions','investigations','followups','decisions','events'].map(k => [k,result.continuity[k]])),
    views: result.views.map(v => ({ kind: v.kind, width: v.viewport.width, runtime: v.runtime_present, paragraphs: v.paragraphs?.length, term: v.term?.text, popup_fits: v.popup?.fits })), failures: result.failures, output: out }, null, 2));
  if (result.failures.length) process.exitCode = 1;
}

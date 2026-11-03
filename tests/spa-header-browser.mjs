// The SPA header and artwork gallery in a real browser, built from source
// (buildSpaHtml) and served by request interception: no Worker, no build, no
// port. Third-party CDNs are unavailable, so artwork goes through the
// sanitizer's fail-closed fallback.
//   - renderHeader() runs on every navigation and data refresh; the document
//     listeners it needs are bound once, so 20 re-renders leave the counts flat;
//   - the Strachey tooltip closes on a click elsewhere;
//   - the footer's Wheeler video still toggles after a header re-render;
//   - the gallery shows every heartbeat artwork scripts/extract-heartbeats.py
//     produces, sanitized, with its styles scoped inside its svg;
//   - it is a modal dialog for the keyboard: focus moves in, stays on the
//     control that redrew, wraps on Tab and returns to the trigger on Escape;
//   - an older journal's artwork (fetched with the journal) opens on itself;
//   - opened from the graph view, where nothing has asked for /api/heartbeats,
//     the gallery fetches the heartbeat artwork and keeps showing the session
//     artwork it opened on when the heartbeats arrive.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import puppeteer from 'puppeteer';

const shellModule = process.env.PHYSPROOF_SHELL_MODULE || '../dashboard/src/html/shell.js';
const { buildSpaHtml } = await import(shellModule);
const html = buildSpaHtml({});
const heartbeats = execFileSync('python3', ['scripts/extract-heartbeats.py', '--json'], { maxBuffer: 64 * 1024 * 1024 });
const withArt = JSON.parse(heartbeats).entries.filter(e => e.svg).length;
assert.ok(withArt > 0, 'heartbeats.md carries artwork');
const state = JSON.stringify({ state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, sessions: [], events: [], lastSync: '2026-10-31T00:00:00Z', sessionsSig: 'fixture' });
const ORIGIN = 'https://physproof.test';
const art = id => '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300"><text x="10" y="50">' + id + '</text></svg>';
const json = (r, body) => r.respond({ status: 200, contentType: 'application/json', body: typeof body === 'string' ? body : JSON.stringify(body) });

const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
try {
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 900 });
  const errors = [];
  page.on('pageerror', e => errors.push(String(e.message || e)));
  await page.evaluateOnNewDocument(() => { try { localStorage.setItem('physproof.welcome.dismissed.v1', '1'); } catch (_) {} });
  await page.setRequestInterception(true);
  page.on('request', r => {
    const u = new URL(r.url());
    if (u.origin !== ORIGIN) return r.abort();
    if (u.pathname === '/live') return r.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: html });
    if (u.pathname === '/api/state') return r.respond({ status: 200, contentType: 'application/json', body: state });
    if (u.pathname === '/api/heartbeats') return r.respond({ status: 200, contentType: 'application/json', body: heartbeats });
    // An older journal: in the full index, not in /api/state's last 30.
    if (u.pathname === '/api/sessions') return json(r, { sessions: [{ id: '900', goal: 'Older journal' }] });
    if (u.pathname === '/api/session/900') return json(r, { session: { id: '900', goal: 'Older journal', markdown: '# Session 900\n\nBody.', svg: art('ART-S900') } });
    return r.respond({ status: 404, contentType: 'application/json', body: '{}' });
  });
  await page.goto(ORIGIN + '/live', { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => typeof appData !== 'undefined' && appData && document.querySelector('#strachey-wrap'), { timeout: 30000 });
  await page.waitForSelector('[data-research-reflections] .hb-card', { timeout: 30000 });

  const cdp = await page.target().createCDPSession();
  async function documentListeners() {
    const { result } = await cdp.send('Runtime.evaluate', { expression: 'document' });
    const { listeners } = await cdp.send('DOMDebugger.getEventListeners', { objectId: result.objectId });
    const counts = {};
    for (const l of listeners) counts[l.type] = (counts[l.type] || 0) + 1;
    return counts;
  }
  const before = await documentListeners();
  for (let i = 0; i < 20; i++) await page.evaluate(() => renderHeader());
  assert.deepEqual(await documentListeners(), before, '20 header re-renders add no document listeners');

  const strachey = () => page.evaluate(() => ({ shown: !!document.querySelector('#strachey-tooltip.visible'), flag: stracheyVisible }));
  assert.equal(await page.$eval('.pp-subtitle', e => getComputedStyle(e).display), 'none', 'compact masthead hides its secondary subtitle');
  await page.evaluate(() => document.querySelector('.strachey-dots').click());
  assert.deepEqual(await strachey(), { shown: true, flag: true }, 'the Strachey quote opens');
  await page.mouse.click(700, 650);
  assert.deepEqual(await strachey(), { shown: false, flag: false }, 'a click elsewhere closes it');

  const wheeler = () => page.evaluate(() => document.getElementById('wheeler-video-popup').classList.contains('visible'));
  await page.evaluate(() => document.querySelector('#footer .wheeler-quote-wrap').scrollIntoView());
  await page.click('#footer .wheeler-quote-wrap');
  assert.equal(await wheeler(), true, 'the Wheeler quote opens its video');
  await page.evaluate(() => renderHeader());
  await page.click('#footer .wheeler-quote-wrap');
  assert.equal(await wheeler(), false, 'after a header re-render the quote still closes it');

  assert.equal(await page.$('.sc-live button[title*="Artwork Gallery"]'), null, 'Live gallery buttons stay removed');
  await page.evaluate(() => navigateTo('graph'));
  await page.waitForSelector('.living-lighthouse button[onclick="openSessionArtGallery()"]');
  const galleryTrigger = '.living-lighthouse button[onclick="openSessionArtGallery()"]';
  const triggerTitle = await page.$eval(galleryTrigger, e => e.getAttribute('title'));
  await page.click(galleryTrigger);
  await page.waitForSelector('#art-lightbox-backdrop .art-lightbox-stage svg', { timeout: 15000 });
  const gallery = await page.evaluate(() => {
    const b = document.getElementById('art-lightbox-backdrop');
    return { counter: (b.textContent.match(/\(1 \/ (\d+)\)/) || [])[1], scripts: b.querySelectorAll('script').length,
      items: window._artGalleryItems.length, heartbeats: window._artGalleryItems.filter(it => /^hb-/.test(it.key)).length };
  });
  assert.equal(gallery.heartbeats, withArt, 'the gallery holds every heartbeat artwork');
  assert.equal(Number(gallery.counter), gallery.items, 'and counts every item it holds');
  const styled = await page.evaluate(() => window._artGalleryItems.map((it, i) => /<style/.test(it.svg) ? i : -1).filter(i => i >= 0));
  for (const i of styled) {
    const s = await page.evaluate(i => {
      window._artGalleryIdx = i; _renderArtGalleryModal();
      const styles = [...document.querySelectorAll('#art-lightbox-backdrop style')];
      return { svg: !!document.querySelector('#art-lightbox-backdrop .art-lightbox-stage svg'),
        loose: styles.filter(x => !x.closest('svg')).length, unscoped: styles.filter(x => !/^\s*@scope/.test(x.textContent)).length };
    }, i);
    assert.deepEqual(s, { svg: true, loose: 0, unscoped: 0 }, 'artwork ' + i + ' keeps its styles scoped inside its svg');
  }
  assert.equal(gallery.scripts, 0);

  // The gallery by keyboard.
  const where = () => page.evaluate(() => { var a = document.activeElement;
    return { inGallery: !!a.closest('#art-lightbox-backdrop'), control: a.id || a.getAttribute('onclick') || a.tagName,
      counter: ((document.getElementById('art-lightbox-backdrop') || { textContent: '' }).textContent.match(/\((\d+) \/ \d+\)/) || [])[1] }; });
  await page.evaluate(() => closeSessionArtGallery());
  await page.focus(galleryTrigger);
  await page.keyboard.press('Enter');
  await page.waitForSelector('#art-lightbox-backdrop .art-lightbox-stage svg');
  assert.deepEqual(await where(), { inGallery: true, control: 'stepSessionArtGallery(-1)', counter: '1' }, 'opening the gallery moves focus into it');
  await page.keyboard.press('Tab');
  await page.keyboard.press('Enter');
  assert.deepEqual(await where(), { inGallery: true, control: 'stepSessionArtGallery(1)', counter: '2' }, 'Next redraws the gallery and keeps focus on Next');
  await page.keyboard.down('Shift'); await page.keyboard.press('Tab'); await page.keyboard.press('Tab'); await page.keyboard.up('Shift');
  assert.equal((await where()).control, 'art-thumb-' + (Math.min(gallery.items, 40) - 1), 'Shift+Tab from the first control wraps to the last (thumbnail)');
  await page.keyboard.press('Tab');
  assert.equal((await where()).control, 'stepSessionArtGallery(-1)', 'and Tab from the last wraps to the first');
  await page.keyboard.press('Escape');
  assert.deepEqual(await page.evaluate(() => ({ open: !!document.getElementById('art-lightbox-backdrop'), focus: document.activeElement.getAttribute('title') })),
    { open: false, focus: triggerTitle }, 'Escape closes it and focus returns to its trigger');

  // An older journal's artwork, fetched with the journal when it is expanded.
  await page.evaluate(() => navigateTo('live'));
  await page.waitForSelector('#je-900', { timeout: 20000 });
  await page.evaluate(() => { if (!document.getElementById('je-900').classList.contains('open')) toggleJournal('900'); });
  await page.waitForSelector('#je-900 .sc-journal-artwork-stage', { timeout: 20000 });
  await page.$eval('#je-900 .research-originals', e => { e.open = true; });
  await page.waitForSelector('#je-900 .sc-journal-artwork-stage', { visible: true });
  await page.evaluate(() => document.querySelector('#je-900 .sc-journal-artwork-stage').scrollIntoView());
  await page.click('#je-900 .sc-journal-artwork-stage');
  await page.waitForSelector('#art-lightbox-backdrop .art-lightbox-stage svg');
  assert.equal(await page.evaluate(() => document.querySelector('#art-lightbox-backdrop .art-lightbox-stage').textContent.trim()), 'ART-S900',
    "an older journal's artwork opens on itself");
  await page.evaluate(() => closeSessionArtGallery());
  assert.deepEqual(errors, [], 'no page errors');
  await page.close();

  // From the graph view, before anything has asked for /api/heartbeats.
  {
    const graph = await browser.newPage();
    await graph.setViewport({ width: 1400, height: 900 });
    graph.on('pageerror', e => errors.push(String(e.message || e)));
    await graph.evaluateOnNewDocument(() => { try { localStorage.setItem('physproof.welcome.dismissed.v1', '1'); } catch (_) {} });
    await graph.setRequestInterception(true);
    const held = [];
    const graphState = JSON.stringify({ state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, events: [], lastSync: '2026-10-31T00:00:00Z', sessionsSig: 'fixture',
      sessions: [{ id: '1025', goal: 'Latest session', markdown: '# Session 1025\n\nBody.', svg: art('ART-S1025') }] });
    graph.on('request', r => {
      const u = new URL(r.url());
      if (u.origin !== ORIGIN) return r.abort();
      if (u.pathname === '/') return r.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: html });
      if (u.pathname === '/api/state') return json(r, graphState);
      if (u.pathname === '/api/heartbeats') return held.push(r);
      return r.respond({ status: 404, contentType: 'application/json', body: '{}' });
    });
    await graph.goto(ORIGIN + '/', { waitUntil: 'load', timeout: 60000 });
    await graph.waitForFunction(() => typeof appData !== 'undefined' && appData && document.querySelector('.living-lighthouse'), { timeout: 30000 });
    assert.equal(held.length, 0, 'the graph view has not asked for heartbeats');
    await graph.click('.living-lighthouse button[onclick="openSessionArtGallery()"]');
    const stage = () => graph.evaluate(() => { var b = document.getElementById('art-lightbox-backdrop');
      return { art: b.querySelector('.art-lightbox-stage').textContent.trim(), counter: (b.textContent.match(/\(\d+ \/ \d+\)/) || [])[0] }; });
    assert.deepEqual(await stage(), { art: 'ART-S1025', counter: '(1 / 1)' }, 'the gallery opens on the artwork the page holds');
    assert.equal(held.length, 1, 'and asks for the heartbeat artwork');
    held[0].respond({ status: 200, contentType: 'application/json', body: JSON.stringify({ entries: [
      { n: 812, label: '812', session: '1025', title: 'Latest heartbeat', svg: art('ART-HB812') },
      { n: 700, label: '700', session: '990', title: 'Older heartbeat', svg: art('ART-HB700') }] }) });
    await graph.waitForFunction(() => window._artGalleryItems.length === 3, { timeout: 10000 }).catch(() => {});
    assert.deepEqual(await stage(), { art: 'ART-S1025', counter: '(3 / 3)' }, 'the heartbeat artwork arrives and the shown artwork stays');
    await graph.close();
  }
  assert.deepEqual(errors, [], 'no page errors');
  console.log('PASS spa header and gallery: flat document listeners over 20 re-renders, Strachey click-away, Wheeler toggle after re-render, ' + withArt + ' heartbeat artworks (' + styled.length + ' with styles) in the gallery, gallery keyboard focus, older journal artwork, heartbeats fetched from the graph view');
} finally {
  await browser.close();
}

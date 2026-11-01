// SPA keyboard and screen-reader behaviour in a real browser, built from source
// (buildSpaHtml) and served by request interception: no Worker, no build, no
// port.
//   - text contrast: the footer, the feed's session separator, every event
//     type in its own row (default Cognition lens) and every TYPE_COLORS value
//     as a label on an untinted row clear 4.5:1 in both themes;
//   - one Escape closes one stacked modal, and focus lands in the modal left
//     on top, also when the command palette is the top layer; with focus
//     drifted to <body>, Escape still closes the layer opened last, palette
//     included, whatever the DOM order;
//   - a data push (fetchData's full path) keeps keyboard focus where it was,
//     and keeps the phone stats panel open;
//   - the header and footer easter eggs are in the Tab order, open with Enter
//     or Space and report aria-expanded, also after the header or footer is
//     redrawn (which keeps focus on them); Escape closes the Strachey quote;
//   - the stats row is a named group, not a live region, and its phone
//     toggle's name is its visible text;
//   - the palette's arrow-key selection is the input's aria-activedescendant;
//   - the Explore popover and the phone sheet carry no menu roles, and each
//     section is a group named by its label.
// Not covered: under the All lens, base.js dims the figure label and raw build
// rows with opacity, below 4.5:1.
import assert from 'node:assert/strict';
import puppeteer from 'puppeteer';

const shellModule = process.env.PHYSPROOF_SHELL_MODULE || '../dashboard/src/html/shell.js';
const clientModule = process.env.PHYSPROOF_CLIENT_MODULE || '../dashboard/src/html/client-app.js';
const { buildSpaHtml } = await import(shellModule);
const { CLIENT_APP_JS } = await import(clientModule);
const html = buildSpaHtml({});
const ORIGIN = 'https://physproof.test';
const cognitive = Object.keys(Function('return {' + CLIENT_APP_JS.match(/\nvar FEED_COGNITIVE_TYPES = \{([\s\S]*?)\};/)[1] + '}')());
const now = Date.parse('2026-10-31T12:00:00Z');
const events = cognitive.map((type, i) => ({ type, target: 'PhysProof/Fixture.lean:' + (i + 1), message: 'Fixture ' + type + '.', timestamp: new Date(now - (cognitive.length - i) * 60000).toISOString() }));
events.push({ type: 'session_end', target: 'session_1024', message: 'end', timestamp: new Date(now - 30000).toISOString() });
events.push({ type: 'insight', target: 'PhysProof/After.lean', message: 'After the boundary.', timestamp: new Date(now - 20000).toISOString() });
let sync = 0;
const state = () => JSON.stringify({ state: { sorry_db: { stats: {}, sorrys: [], nodes: [] } }, sessions: [], events,
  lastSync: new Date(now + sync * 1000).toISOString(), lastActivity: new Date(now).toISOString(), sessionsSig: 'fixture' });

const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });
const errors = [];
async function open(route, { width = 1400, height = 900, scheme = 'light' } = {}) {
  const page = await browser.newPage();
  await page.setViewport({ width, height });
  await page.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: scheme }]);
  page.on('pageerror', e => errors.push(String(e.message || e)));
  await page.evaluateOnNewDocument(() => { try { localStorage.setItem('physproof.welcome.dismissed.v1', '1'); } catch (_) {} });
  await page.setRequestInterception(true);
  page.on('request', r => {
    const u = new URL(r.url());
    if (u.origin !== ORIGIN) return r.abort();
    if (u.pathname === '/live' || u.pathname === '/') return r.respond({ status: 200, contentType: 'text/html; charset=utf-8', body: html });
    if (u.pathname === '/api/state') return r.respond({ status: 200, contentType: 'application/json', body: state() });
    return r.respond({ status: 404, contentType: 'application/json', body: '{}' });
  });
  await page.goto(ORIGIN + route, { waitUntil: 'load', timeout: 60000 });
  await page.waitForFunction(() => typeof appData !== 'undefined' && appData && document.querySelector('#stats-inline [onclick]'), { timeout: 30000 });
  return page;
}
// WCAG ratio of an element's text over what is behind it, compositing every
// ancestor's background and opacity (colours normalised through a canvas).
const CONTRAST = `window.__ratio = function(el) {
  var cv = document.createElement('canvas'); cv.width = cv.height = 1; var x = cv.getContext('2d', { willReadFrequently: true });
  function rgba(c) { x.clearRect(0, 0, 1, 1); x.fillStyle = '#000'; x.fillStyle = c; x.fillRect(0, 0, 1, 1); var d = x.getImageData(0, 0, 1, 1).data; return [d[0], d[1], d[2], d[3] / 255]; }
  function over(t, u) { var a = t[3]; return [t[0]*a + u[0]*(1-a), t[1]*a + u[1]*(1-a), t[2]*a + u[2]*(1-a), 1]; }
  function lum(c) { var f = function(v) { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }; return 0.2126*f(c[0]) + 0.7152*f(c[1]) + 0.0722*f(c[2]); }
  var chain = []; for (var n = el; n && n.nodeType === 1; n = n.parentElement) chain.push(n);
  var bg = [255, 255, 255, 1], op = 1;
  for (var i = chain.length - 1; i >= 0; i--) { var cs = getComputedStyle(chain[i]); bg = over(rgba(cs.backgroundColor), bg); op *= parseFloat(cs.opacity); }
  var fg = rgba(getComputedStyle(el).color); fg[3] *= op;
  var a = lum(over(fg, bg)), b = lum(bg);
  return Math.round((Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05) * 100) / 100;
};`;
const focused = page => page.evaluate(() => { var a = document.activeElement; return a && a !== document.body ? (a.id || a.getAttribute('data-nav') || a.getAttribute('onclick') || a.tagName) : 'BODY'; });
const push = async page => { sync++; await page.evaluate(() => fetchData()); };
try {
  // ---- Contrast -----------------------------------------------------------
  for (const scheme of ['light', 'dark']) {
    const page = await open('/live', { scheme });
    await page.waitForSelector('.event-session-sep', { timeout: 20000 });
    await page.evaluate(CONTRAST);
    const r = await page.evaluate(types => {
      var q = function(s) { return document.querySelector(s); }, low = [];
      function check(name, el) { if (!el) low.push(name + ' missing'); else if (__ratio(el) < 4.5) low.push(name + ' ' + __ratio(el)); }
      check('footer attribution', q('#footer .wheeler-quote-wrap > span'));
      check('footer Analytics', q('#footer a[onclick*="showAnalytics"]'));
      check('footer Privacy', q('#footer a[onclick*="privacy-modal"]'));
      check('session separator', q('.event-session-sep'));
      types.forEach(function(t) { check(t + ' row', q('.event.ev-' + t + ' .event-type')); });
      // The palette itself, each value as a label on an untinted feed row.
      var row = document.createElement('div'); row.className = 'event'; row.innerHTML = '<div class="event-top"></div>';
      q('.event').parentNode.appendChild(row);
      Object.keys(TYPE_COLORS).forEach(function(t) {
        var el = document.createElement('div'); el.className = 'event-type'; el.style.color = TYPE_COLORS[t]; el.textContent = t;
        row.firstChild.appendChild(el); check(t + ' colour', el); el.remove();
      });
      row.remove();
      return { low: low, colours: Object.keys(TYPE_COLORS).length };
    }, cognitive);
    assert.deepEqual(r.low, [], scheme + ': text below 4.5:1');
    assert.ok(r.colours > 40, 'the whole TYPE_COLORS palette was measured');
    await page.close();
  }

  // ---- Escape on stacked modals -------------------------------------------
  {
    const page = await open('/live');
    const layers = () => page.evaluate(() => ({ open: Array.from(document.querySelectorAll('.modal-overlay')).filter(m => m.style.display && m.style.display !== 'none').map(m => m.id),
      focusIn: (document.activeElement.closest && document.activeElement.closest('.modal-overlay') || {}).id || null }));
    // The middle modal opened from the header, the top one from inside it.
    await page.evaluate(() => { openModal('readme-modal', document.getElementById('searchBtn')); });
    await page.evaluate(() => { openModal('claude-md-modal', document.getElementById('nav-more-btn')); });
    await page.evaluate(() => { openModal('privacy-modal', document.querySelector('#claude-md-modal .modal-close')); });
    await page.keyboard.press('Escape');
    assert.deepEqual(await layers(), { open: ['readme-modal', 'claude-md-modal'], focusIn: 'claude-md-modal' }, 'one Escape closes only the top modal');
    await page.keyboard.press('Escape');
    assert.deepEqual(await layers(), { open: ['readme-modal'], focusIn: 'readme-modal' }, 'focus goes into the modal left open, not to its header trigger');
    await page.keyboard.press('Escape');
    assert.deepEqual(await layers(), { open: [], focusIn: null });
    assert.equal(await focused(page), 'searchBtn', 'closing the last modal returns focus to its trigger');
    await page.evaluate(() => { openModal('readme-modal', document.getElementById('searchBtn')); });
    await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
    await page.waitForSelector('#cmdk-input');
    await page.keyboard.press('Escape');
    assert.deepEqual(await layers(), { open: ['readme-modal'], focusIn: 'readme-modal' }, 'Escape in the palette closes the palette alone');
    await page.evaluate(() => closeModal('readme-modal'));
    // Focus drifted to <body>: the document safety net closes the layer opened
    // last. readme-modal sits before privacy-modal in the shell.
    await page.evaluate(() => { openModal('privacy-modal', document.getElementById('searchBtn')); openModal('readme-modal', document.querySelector('#privacy-modal .modal-close')); document.activeElement.blur(); });
    await page.keyboard.press('Escape');
    assert.deepEqual((await layers()).open, ['privacy-modal'], 'from <body>, Escape closes the modal opened last, not the last in the DOM');
    await page.evaluate(() => closeModal('privacy-modal'));
    await page.evaluate(() => openModal('readme-modal', document.getElementById('searchBtn')));
    await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
    await page.waitForSelector('#cmdk-input');
    await page.evaluate(() => document.activeElement.blur());
    await page.keyboard.press('Escape');
    assert.deepEqual({ open: (await layers()).open, palette: await page.evaluate(() => ({ shown: !!document.getElementById('cmdk-overlay'), flag: _cmdkOpen })) },
      { open: ['readme-modal'], palette: { shown: false, flag: false } }, 'from <body>, Escape closes the palette over a modal, and the palette is closed for good');
    await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
    assert.ok(await page.evaluate(() => !!document.getElementById('cmdk-input')), 'so Cmd-K opens it again');
    await page.close();
  }

  // ---- Focus across a data push --------------------------------------------
  {
    const page = await open('/live');
    await page.focus('#searchBtn');
    await push(page);
    assert.equal(await focused(page), 'searchBtn', 'a push keeps focus on a header control');
    const pill = await page.evaluate(() => { var p = document.querySelectorAll('#stats-inline [onclick]')[1]; p.focus(); return p.getAttribute('onclick'); });
    await push(page);
    assert.equal(await focused(page), pill, 'a push keeps focus on a stats pill');
    await page.focus('#header nav a[data-nav="papers"]');
    await page.evaluate(() => { renderHeader(); renderStats(); });
    assert.equal(await focused(page), 'papers', 'so does the popstate and resize re-render');
    await page.close();
    const phone = await open('/live', { width: 375, height: 812 });
    await phone.evaluate(() => document.getElementById('stats-toggle-btn').click());
    await phone.focus('#stats-toggle-btn');
    await push(phone);
    assert.deepEqual(await phone.evaluate(() => ({ focus: document.activeElement.id, open: !!document.querySelector('.pp-stats-extra.expanded'),
      text: document.getElementById('stats-toggle-btn').textContent, expanded: document.getElementById('stats-toggle-btn').getAttribute('aria-expanded') })),
    { focus: 'stats-toggle-btn', open: true, text: 'less', expanded: 'true' }, 'the phone stats panel stays open and focused across a push');
    await phone.close();
  }

  // ---- Easter eggs by keyboard ---------------------------------------------
  {
    const page = await open('/live');
    const tabFrom = async (sel, back) => {
      await page.focus(sel);
      if (back) await page.keyboard.down('Shift');
      await page.keyboard.press('Tab');
      if (back) await page.keyboard.up('Shift');
      return page.evaluate(() => document.activeElement.id || document.activeElement.className);
    };
    assert.equal(await tabFrom('h1 a[onclick*="PhysProof.lean"]'), 'alffa-wrap', 'the alffa mark follows the wordmark in the Tab order');
    assert.equal(await tabFrom('#footer a[href="/glossary"]', true), 'wheeler-quote', 'the Wheeler quote precedes the footer Glossary link');
    const egg = async (sel, key, popup) => {
      await page.focus(sel); await page.keyboard.press(key);
      return page.evaluate((sel, popup) => ({ open: document.querySelector(popup).classList.contains('visible'), expanded: document.querySelector(sel).getAttribute('aria-expanded') }), sel, popup);
    };
    assert.deepEqual(await egg('#alffa-wrap', 'Enter', '#alffa-video-popup'), { open: true, expanded: 'true' }, 'Enter opens the alffa video');
    await page.evaluate(() => renderHeader());
    assert.deepEqual(await page.evaluate(() => ({ expanded: document.getElementById('alffa-wrap').getAttribute('aria-expanded'), focus: document.activeElement.id })),
      { expanded: 'true', focus: 'alffa-wrap' }, 'a header redraw keeps the open state and the focus');
    assert.deepEqual(await egg('#alffa-wrap', 'Enter', '#alffa-video-popup'), { open: false, expanded: 'false' }, 'and closes it');
    const quote = () => page.evaluate(() => ({ open: document.getElementById('strachey-tooltip').classList.contains('visible'), focus: document.activeElement.id,
      expanded: document.getElementById('strachey-dots').getAttribute('aria-expanded') }));
    assert.deepEqual(await egg('#strachey-dots', ' ', '#strachey-tooltip'), { open: true, expanded: 'true' }, 'Space opens the Strachey quote');
    await page.focus('#strachey-tooltip-close'); await page.keyboard.press('Enter');
    assert.deepEqual(await quote(), { open: false, focus: 'strachey-dots', expanded: 'false' }, 'its close button hands focus back');
    await egg('#strachey-dots', ' ', '#strachey-tooltip');
    await page.focus('#strachey-tooltip-close'); await page.keyboard.press('Escape');
    assert.deepEqual(await quote(), { open: false, focus: 'strachey-dots', expanded: 'false' }, 'Escape closes it and hands focus back too');
    assert.deepEqual(await egg('#footer .wheeler-quote-wrap', 'Enter', '#wheeler-video-popup'), { open: true, expanded: 'true' }, 'Enter opens the Wheeler video');
    await page.evaluate(() => renderFooter());
    assert.deepEqual(await page.evaluate(() => ({ expanded: document.querySelector('#footer .wheeler-quote-wrap').getAttribute('aria-expanded'), focus: document.activeElement.id })),
      { expanded: 'true', focus: 'wheeler-quote' }, 'the footer rewrite after the first data load keeps the open state and the focus');
    assert.deepEqual(await egg('#footer .wheeler-quote-wrap', 'Enter', '#wheeler-video-popup'), { open: false, expanded: 'false' }, 'and closes it');
    await page.close();
  }

  // ---- Stats row and its phone toggle --------------------------------------
  {
    const page = await open('/live', { width: 375, height: 812 });
    assert.deepEqual(await page.evaluate(() => { var r = document.getElementById('stats-inline'); return [r.getAttribute('role'), r.getAttribute('aria-live'), r.getAttribute('aria-label')]; }),
      ['group', null, 'Project metrics'], 'the stats row is a named group, not a live region');
    for (const state of ['more', 'less']) {
      const ax = await page.accessibility.snapshot({ root: await page.$('#stats-toggle-btn'), interestingOnly: false });
      const text = await page.evaluate(() => document.getElementById('stats-toggle-btn').textContent);
      assert.equal(text, state);
      assert.ok(ax.name.includes(text), 'the toggle is named by its visible text (' + ax.name + ' / ' + text + ')');
      await page.evaluate(() => document.getElementById('stats-toggle-btn').click());
    }
    await page.close();
  }

  // ---- Palette active descendant -------------------------------------------
  {
    const page = await open('/live');
    await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
    await page.waitForSelector('#cmdk-input');
    await page.keyboard.type('glossary');
    await page.waitForFunction(() => document.querySelectorAll('#cmdk-results [role="option"]').length > 3);
    await page.keyboard.press('ArrowDown'); await page.keyboard.press('ArrowDown');
    const sel = () => page.evaluate(() => { var i = document.getElementById('cmdk-input'), s = document.querySelector('#cmdk-results [aria-selected="true"]');
      return { role: i.getAttribute('role'), controls: i.getAttribute('aria-controls'), active: i.getAttribute('aria-activedescendant'), selected: s && s.id, index: Array.from(s.parentNode.children).indexOf(s) }; });
    assert.deepEqual(await sel(), { role: 'combobox', controls: 'cmdk-results', active: 'cmdk-opt-2', selected: 'cmdk-opt-2', index: 2 }, 'arrow keys move the active descendant with the selection');
    await page.hover('#cmdk-opt-0');
    assert.equal((await sel()).active, 'cmdk-opt-0', 'so does the pointer');
    await page.close();
  }

  // ---- Explore popover and phone sheet --------------------------------------
  {
    const roles = (page, sel) => page.evaluate(sel => {
      var root = document.querySelector(sel);
      return { menuRoles: root.querySelectorAll('[role="menu"],[role="menuitem"]').length + (/^menu/.test(root.getAttribute('role') || '') ? 1 : 0),
        sections: Array.from(root.querySelectorAll('.more-section')).map(function(s) { var l = document.getElementById(s.getAttribute('aria-labelledby'));
          return s.getAttribute('role') === 'group' && l && s.contains(l) && l.textContent.trim().length > 0; }) };
    }, sel);
    const page = await open('/live');
    await page.click('#nav-more-btn');
    const desk = await roles(page, '#nav-more-popover');
    assert.equal(desk.menuRoles, 0, 'no menu roles in the Explore popover');
    assert.ok(desk.sections.length >= 4 && desk.sections.every(Boolean), 'each Explore section is a group named by its own label');
    await page.close();
    const phone = await open('/live', { width: 375, height: 812 });
    await phone.click('#tab-more-toggle');
    await phone.waitForSelector('#tab-more-menu');
    const sheet = await roles(phone, '#tab-more-menu');
    assert.equal(sheet.menuRoles, 0, 'no menu roles in the phone sheet');
    assert.ok(sheet.sections.length >= 4 && sheet.sections.every(Boolean), 'each sheet section is a group named by its own label');
    assert.equal(await phone.evaluate(() => { var ids = Array.from(document.querySelectorAll('.more-label[id]')).map(e => e.id); return ids.length - new Set(ids).size; }), 0,
      'the popover and the sheet do not share label ids');
    await phone.close();
  }
  assert.deepEqual(errors, [], 'no page errors');
  console.log('PASS spa a11y: contrast (footer, separator, ' + cognitive.length + ' feed rows, full palette, both themes), one Escape per modal (also from <body>), focus across a push, keyboard easter eggs (across redraws, Escape), stats group and toggle name, palette active descendant, menus without menu roles');
} finally {
  await browser.close();
}

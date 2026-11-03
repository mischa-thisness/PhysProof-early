// Shared design contract, exercised against the real Worker HTML and fonts.
// Run against a served build: node tests/design-system-browser.mjs --url URL
// --all covers every registered satellite. Third-party CDNs are deliberately
// unavailable: this checks the self-hosted interface, not KaTeX/D3 rendering.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import puppeteer from 'puppeteer';
import { SITE_PAGES } from '../dashboard/src/lib/site-registry.js';

const args = process.argv.slice(2);
const flag = (name, fallback) => args.includes(name) ? args[args.indexOf(name) + 1] : fallback;
const base = flag('--url', 'http://localhost:8787');
const out = flag('--out', '/tmp/physproof-design-audit');
fs.mkdirSync(out, { recursive:true });
const spa = ['/', '/live', '/papers', '/progress', '/roadmap', '/sorrys', '/awareness/live', '/falsifiers', '/lessons', '/honest-history', '/axiom-simulator'];
const satellites = args.includes('--all') ? SITE_PAGES.map(p => p.href) : ['/atlas', '/glossary', '/awareness', '/chsh', '/darwinism', '/openai-math', '/explain/spectral-gap'];
const routes = flag('--routes', '').split(',').filter(Boolean).length
  ? flag('--routes', '').split(',')
  : [...new Set([...spa, ...satellites])];
const reports = [];
const failures = [];
const browser = await puppeteer.launch({ headless:true, args:['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] });

async function newPage(theme, width, height) {
  const page = await browser.newPage();
  await page.setViewport({ width, height });
  await page.evaluateOnNewDocument(t => {
    localStorage.setItem('theme', t);
    localStorage.setItem('physproof.welcome.dismissed.v1', '1');
  }, theme);
  await page.setRequestInterception(true);
  page.on('request', r => {
    const u = new URL(r.url());
    if (u.origin === new URL(base).origin || ['data:', 'blob:'].includes(u.protocol)) return r.continue();
    return r.abort();
  });
  return page;
}
async function open(page, route) {
  const response = await page.goto(base + route, { waitUntil:'domcontentloaded', timeout:30000 });
  assert.equal(response.status(), 200, 'Route must serve successfully');
  await page.waitForFunction(() => !document.querySelector('#content') || document.querySelector('#content').innerText.length > 100, { timeout:25000 });
  await page.evaluate(() => document.fonts.load('400 15px "Source Sans 3"'));
  if (route==='/atlas') {
    await page.waitForFunction(() => {
      const s=document.querySelector('#atlas-status');
      return s && !/Loading the atlas/.test(s.textContent);
    }, { timeout:20000 }).catch(()=>{});
  }
  await new Promise(r => setTimeout(r, 700));
}
function check(condition, message) {
  if (!condition) throw new Error(message);
}
try {
  // Both themes on phone and desktop. Extra narrow/tablet/landscape widths
  // exercise the shell once per breakpoint instead of duplicating every paper.
  const cases = routes.flatMap(route => ['light', 'dark'].flatMap(theme => [390, 1440].map(width => ({ route, theme, width, height:width===390?844:1000 }))));
  if (!args.includes('--routes')) {
    for (const width of [320, 600, 768, 1024, 1280]) for (const route of ['/', '/live', '/papers']) cases.push({ route, theme:'light', width, height:width===320?568:900 });
    for (const route of ['/', '/live', '/papers']) cases.push({ route, theme:'dark', width:844, height:390 });
  }
  for (const c of cases) {
    const page = await newPage(c.theme, c.width, c.height);
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    const name = (c.route==='/'?'root':c.route.slice(1).replaceAll('/','-'))+'-'+c.width+'x'+c.height+'-'+c.theme;
    try {
      await open(page, c.route);
      const result = await page.evaluate(() => {
        const body = getComputedStyle(document.body);
        const header = document.querySelector('#header');
        const content = document.querySelector('#content');
        const probe = document.createElement('span');
        document.body.appendChild(probe);
        const color = token => { probe.style.color='var('+token+')'; return getComputedStyle(probe).color; };
        const colors = Object.fromEntries(['--text', '--text2', '--text3', '--accent', '--green', '--amber', '--red', '--bg1'].map(t => [t,color(t)]));
        probe.remove();
        return {
          overflow:document.documentElement.scrollWidth-innerWidth,
          header:header?.getBoundingClientRect().height || 0,
          contentHeight:content?.getBoundingClientRect().height || 0,
          contentLength:(content || document.body).innerText.length,
          font:body.fontFamily, fontLoaded:document.fonts.check('400 15px "Source Sans 3"'),
          reading:document.body.classList.contains('pp-reading'),
          colors, theme:document.documentElement.dataset.theme,
          bottomTabs:!!document.querySelector('#bottom-tab-bar') && getComputedStyle(document.querySelector('#bottom-tab-bar')).display!=='none',
          designLast:!header || !!document.getElementById('pp-design-system'),
          atlas:!!document.querySelector('#atlas-stage') && document.querySelectorAll('#atlas-bar button').length>=4,
          journalHeaderOverflow:(() => { const h=document.querySelector('.journal-header'), l=document.querySelector('.journal-limits'); return h && l && h.getBoundingClientRect().height ? l.getBoundingClientRect().bottom-h.getBoundingClientRect().bottom : 0; })(),
          research:(() => { const root=document.querySelector('.sc-unified'); if(!root)return null; const visible=e=>!!e&&getComputedStyle(e).display!=='none'; return { frames:root.querySelector('.main').children.length, journal:visible(root.querySelector('.research-journal')), activity:visible(root.querySelector('.feed')), nestedContext:!!root.querySelector('.research-journal .research-context'), oldFrame:!!root.querySelector('.main > .heartbeats-panel,.main > .sc-context'), tabs:Array.from(root.querySelectorAll('.live-subnav button')).map(e=>e.textContent.trim()) }; })(),
        };
      });
      check(c.route==='/atlas'?result.atlas:result.contentLength>100, 'Page has no meaningful content');
      check(result.overflow<=2, 'Horizontal overflow: '+result.overflow+'px');
      check(result.fontLoaded, 'Self-hosted interface font did not load');
      check(result.font.includes(result.reading?'Crimson Pro':'Source Sans 3'), 'Unexpected body font: '+result.font);
      check(result.designLast, 'Shared design contract absent');
      check(result.journalHeaderOverflow<=1,'Journal quota controls spill out of the header');
      if(c.route==='/live') {
        check(result.research?.frames===2 && result.research.nestedContext && !result.research.oldFrame, 'Live must compose context and reflections into one journal beside Activity');
        check(result.research.journal, 'Default Live journal is hidden');
        check(result.research.activity===(c.width>=1024), 'Activity visibility does not match the selected responsive subview');
        check(result.research.tabs.length===2, 'Compact Live navigation must have two subviews');
      }
      const metadata = SITE_PAGES.find(p=>p.href===c.route);
      if (!metadata?.darkOnly || c.route==='/atlas') check(result.theme===c.theme, 'Theme preference lost');
      if (spa.includes(c.route)) {
        check(result.contentHeight>=Math.min(210,c.height*.42), 'Chrome leaves too little content: '+result.contentHeight+'px');
        if (c.width<600) { check(result.header<=300, 'Phone header exceeds 300px'); check(result.bottomTabs,'Phone navigation missing'); }
      }
      function luminance(css) {
        const values=css.match(/[\d.]+/g).slice(0,3).map(v=>Number(v)/255).map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4);
        return values[0]*.2126+values[1]*.7152+values[2]*.0722;
      }
      const bg=luminance(result.colors['--bg1']);
      for(const [token,value] of Object.entries(result.colors).filter(([t])=>t!=='--bg1')) {
        const fg=luminance(value), contrast=(Math.max(fg,bg)+.05)/(Math.min(fg,bg)+.05);
        check(contrast>=4.5, token+' contrast '+contrast.toFixed(2)+' below AA on cards');
      }
      check(!errors.length, 'Page errors: '+errors.join('; '));
      await page.screenshot({ path:path.join(out,name+'.png') });
      reports.push({ ...c, ...result, errors, status:'pass' });
      console.log('PASS',name,'header='+Math.round(result.header),'overflow='+result.overflow);
    } catch(e) {
      failures.push(name+': '+e.message);
      reports.push({ ...c, status:'fail', error:e.message });
      console.error('FAIL',name,e.message);
      await page.screenshot({ path:path.join(out,name+'-FAILED.png') }).catch(()=>{});
    } finally { await page.close(); }
  }
  // Real controls: palette, graph state, phone disclosure, theme persistence.
  const page = await newPage('light', 1440, 1000);
  try {
    await open(page,'/');
    await page.keyboard.down('Control'); await page.keyboard.press('k'); await page.keyboard.up('Control');
    await page.waitForSelector('#cmdk-input', { visible:true });
    await page.keyboard.press('Escape');
    await page.waitForSelector('#cmdk-input', { hidden:true });
    await page.click('#graph-options-toggle');
    check(await page.$eval('#graph-options-toggle', e => e.getAttribute('aria-expanded') === 'true'), 'Graph Options disclosure state not exposed');
    await page.click('.graph-controls button[onclick*="onlyFrontier"]');
    check(await page.$eval('.graph-controls button[onclick*="onlyFrontier"]',e=>e.getAttribute('aria-pressed')==='true'),'Graph filter state not exposed');
    await page.setViewport({ width:390, height:844 });
    await open(page,'/papers');
    await page.click('#tab-more-toggle');
    await page.waitForSelector('#tab-more-menu', { visible:true });
    check(await page.$eval('#tab-more-menu',e=>e.scrollHeight>100),'Phone Explore menu empty');
    await page.click('#tab-more-toggle');
    check(!await page.$('#tab-more-menu'),'Phone menu did not close');
    await page.emulateMediaFeatures([{ name:'prefers-reduced-motion',value:'reduce' }]);
    const duration=await page.$eval('.pp-paper-card',e=>getComputedStyle(e).transitionDuration);
    check(duration.split(',').every(n=>parseFloat(n)<.01),'Reduced-motion setting ignored');
    console.log('PASS interactions: keyboard palette, graph filter state, mobile menu, reduced motion');
  } catch(e) { failures.push('Interactions: '+e.message); console.error('FAIL interactions',e.message); }
  finally { await page.close(); }
} finally {
  await browser.close();
  fs.writeFileSync(path.join(out,'report.json'), JSON.stringify({ reports, failures },null,2));
}
console.log(reports.length+' route/theme/viewport cases; '+failures.length+' failures.');
if(failures.length) process.exitCode=1;

#!/usr/bin/env node
// Exercise real browser behavior with controlled event history and clock.
const assert = require('node:assert/strict');
const puppeteer = require('puppeteer');
const base = process.argv[2] || 'http://127.0.0.1:8793';
const now = Date.parse('2026-10-07T06:00:00Z');
const event = (id, type, target, age = 0) => ({event_id:id, type, target,
  timestamp:new Date(now - age).toISOString(), investigation_id:'openai-math-integration',
  agent:'Codex', message:'Checked result ' + id, analogy:'A fitted piece.', analogy_conf:90});
let rows = [event('old-proof','milestone','openai-math-verified:A04'),
  {...event('other','milestone','openai-math-verified:A99'), investigation_id:'another-investigation'}];
let failure = false;
async function until(page, predicate) {
  for (let i = 0; i < 100; i++) {
    if (await page.evaluate(predicate)) return;
    await new Promise(r => setTimeout(r, 50));
  }
  throw new Error('Timed out: ' + predicate);
}
(async () => {
  const browser = await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']});
  try {
    const page = await browser.newPage(), errors = [];
    page.on('pageerror', e => errors.push(e.message));
    await page.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);
    await page.evaluateOnNewDocument(n => {
      window.testNow = n; Date.now = () => window.testNow;
      window.testPolls = []; const original = window.setInterval;
      window.setInterval = (fn, ms, ...args) => ms === 30000 ? window.testPolls.push(fn) : original(fn,ms,...args);
    }, now);
    await page.setRequestInterception(true);
    page.on('request', req => req.url().includes('/api/events?') ? req.respond({status:failure?503:200,contentType:'application/json',body:JSON.stringify(rows)}) : req.continue());
    await page.goto(base + '/openai-math', {waitUntil:'networkidle0'});
    await until(page, () => !document.getElementById('workshop-replay').disabled);
    assert.equal(await page.$$eval('#workshop-feed li', a => a.length),1);
    assert.equal(await page.$eval('#workshop-stage', n => n.dataset.celebrate),undefined,'no celebration on initial history load');
    assert.equal(await page.$eval('#workshop-stage', n => n.dataset.paused),'true','respects reduced motion');
    await page.click('#workshop-replay');
    assert.match(await page.$eval('#workshop-announcement', n => n.textContent),/^Replay/);
    rows.unshift(event('new-proof','milestone','openai-math-verified:A06'));
    await page.evaluate(() => window.testPolls.forEach(fn => fn()));
    await until(page, () => document.getElementById('workshop-announcement').textContent.includes('new-proof'));
    assert.match(await page.$eval('#workshop-announcement', n => n.textContent),/^Verified milestone/);
    await page.evaluate(() => document.getElementById('workshop-announcement').textContent = 'No duplicate');
    await page.evaluate(() => window.testPolls.forEach(fn => fn()));
    await new Promise(r => setTimeout(r,200));
    assert.equal(await page.$eval('#workshop-announcement', n => n.textContent),'No duplicate');
    rows.unshift(event('unverified','milestone','openai-math-integration'));
    await page.evaluate(() => window.testPolls.forEach(fn => fn()));
    await until(page, () => document.querySelector('#workshop-feed li').textContent.includes('unverified'));
    assert.equal(await page.$eval('#workshop-announcement', n => n.textContent),'No duplicate','generic milestone cannot ring bell');
    await page.evaluate(() => {window.testNow += 16*60*1000;window.testPolls.forEach(fn => fn());});
    await until(page, () => document.getElementById('workshop-state').textContent.includes('No recent checkpoint'));
    assert.equal(await page.$eval('#workshop-stage', n => n.dataset.recent),'false');
    rows = [event('idle','strategy','openai-math-idle',-16*60*1000)];
    await page.evaluate(() => window.testPolls.forEach(fn => fn()));
    await until(page, () => document.getElementById('workshop-state').textContent.includes('paused or complete'));
    failure = true;
    await page.evaluate(() => window.testPolls.forEach(fn => fn()));
    await until(page, () => document.getElementById('workshop-state').textContent.includes('Live feed unavailable'));
    assert.equal(await page.$eval('#workshop-stage', n => n.dataset.recent),'false');
    assert.deepEqual(errors,[]);
    console.log('PASS: investigation filtering, no historical auto-celebration, verified-only bell, deduplication, replay labeling, stale/idle/offline status, reduced motion and no browser errors.');
  } finally { await browser.close(); }
})().catch(e => {console.error(e);process.exitCode=1;});

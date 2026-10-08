#!/usr/bin/env node
// Render the real artwork sanitizer beside another diagram, in a real browser.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const puppeteer = require('puppeteer');
const source = fs.readFileSync('dashboard/src/html/client-app.js', 'utf8');
const helpers = source.slice(source.indexOf('function ppScopeSvgStyles('),
  source.indexOf('function ppSvgResponsive('));
assert.ok(helpers.includes('function ppSanitizeSvg('));

(async () => {
  const browser = await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-dev-shm-usage']});
  try {
    const page = await browser.newPage();
    await page.setContent('<svg><text id="neighbor">Neighbor</text></svg><div id="art"></div>');
    await page.addScriptTag({content:helpers});
    await page.evaluate(() => {
      window.fixture = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        + '<defs><style>text { fill: rgb(255,0,0); } .token { animation: scopedArtMove 3s infinite; }'
        + '@keyframes scopedArtMove { from { opacity: .2; } to { opacity: 1; } }'
        + '@media (prefers-reduced-motion: reduce) { .token { animation: none; } }</style></defs>'
        + '<text id="inside" class="token">Inside</text></svg>';
      document.getElementById('art').innerHTML = ppSanitizeSvg(window.fixture);
    });
    const styles = () => page.evaluate(() => ({
      outside:getComputedStyle(document.getElementById('neighbor')).fill,
      inside:getComputedStyle(document.getElementById('inside')).fill,
      animation:getComputedStyle(document.getElementById('inside')).animationName,
      keyframes:document.getElementById('inside').getAnimations().length
    }));
    assert.deepEqual(await styles(), {
      outside:'rgb(0, 0, 0)',inside:'rgb(255, 0, 0)',animation:'scopedArtMove',keyframes:1
    });
    await page.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);
    assert.equal((await styles()).animation,'none');
    // Re-rendering must preserve the scope and must not lose the artwork.
    await page.evaluate(() => {
      const art = document.getElementById('art');
      art.innerHTML = ppSanitizeSvg(art.innerHTML);
    });
    assert.equal((await styles()).inside,'rgb(255, 0, 0)');
    assert.equal((await styles()).outside,'rgb(0, 0, 0)');
    await page.evaluate(() => {
      document.getElementById('art').innerHTML = ppSanitizeSvg(
        '<svg xmlns="http://www.w3.org/2000/svg"><style>} text {fill: blue} </style><text id="inside">Malformed CSS</text></svg>');
    });
    assert.equal((await styles()).outside,'rgb(0, 0, 0)','malformed CSS cannot escape');
    assert.equal(await page.evaluate(() => ppSanitizeSvg('<svg><style>text{fill:red}</style>')),'');
    const fallback = await page.evaluate(() => {
      Object.defineProperty(window,'CSSScopeRule',{value:undefined,configurable:true});
      document.getElementById('art').innerHTML = ppSanitizeSvg(window.fixture);
      return {styles:document.querySelectorAll('#art style').length,
        text:document.querySelector('#art text').textContent,
        neighbor:getComputedStyle(document.getElementById('neighbor')).fill};
    });
    assert.deepEqual(fallback,{styles:0,text:'Inside',neighbor:'rgb(0, 0, 0)'});
    console.log('PASS: diagram selector isolation, styles in defs, CSS animation, reduced motion, repeated rendering, malformed CSS/XML and unsupported-browser fallback.');
  } finally { await browser.close(); }
})().catch(e => {console.error(e);process.exitCode=1;});

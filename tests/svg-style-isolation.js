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
    // Without DOMPurify the fallback walks the parsed DOM: handler spellings
    // a regex missed (tab before '='), SMIL that rewrites href, entity-encoded
    // javascript: URLs and script all go; fragments and http(s) links stay.
    const hostile = await page.evaluate(() => {
      const out = ppSanitizeSvg('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">'
        + '<rect id="r" onclick\t="alert(1)" onload="alert(2)"/>'
        + '<a id="a1" href="java&#x09;script:alert(3)"><animate attributeName="href" to="javascript:alert(4)"/><text>x</text></a>'
        + '<a id="a2" xlink:href="javascript:alert(5)"><set attributeName="href" to="javascript:alert(6)"/></a>'
        + '<a id="a3" href="https://example.org/">ok</a><use id="u" href="#r"/>'
        + '<script>alert(7)</script><foreignObject><div>x</div></foreignObject></svg>');
      const box = document.createElement('div');
      box.innerHTML = out;
      return {out, handlers: Array.from(box.querySelectorAll('*')).some(el => Array.from(el.attributes).some(a => /^on/i.test(a.name))),
        a1: box.querySelector('#a1').getAttribute('href'), a2: box.querySelector('#a2').getAttribute('xlink:href'),
        a3: box.querySelector('#a3').getAttribute('href'), use: box.querySelector('#u').getAttribute('href'),
        active: box.querySelectorAll('script,foreignObject,animate,set').length};
    });
    assert.equal(hostile.handlers, false, 'no on* attribute survives: ' + hostile.out);
    assert.deepEqual([hostile.a1, hostile.a2, hostile.a3, hostile.use, hostile.active], [null, null, 'https://example.org/', '#r', 0]);
    assert.equal(await page.evaluate(() => ppSanitizeSvg('<div onclick="x">not svg</div>')), '', 'a non-SVG root renders as nothing');
    // XML that the HTML parser reads differently once the string goes through
    // innerHTML: an empty comment, a processing instruction, CDATA inside a
    // style that sits in an HTML integration point, breakout tags and an
    // attribute value carrying markup must not yield a live handler.
    const differential = await page.evaluate(() => {
      const inputs = [
        '<svg xmlns="http://www.w3.org/2000/svg"><!--><img src="x" onerror="alert(1)">--></svg>',
        '<svg xmlns="http://www.w3.org/2000/svg"><?x ><img src="x" onerror="alert(2)">?></svg>',
        '<svg xmlns="http://www.w3.org/2000/svg"><title><style><![CDATA[</style><img src="x" onerror="alert(3)">]]></style></title></svg>',
        '<svg xmlns="http://www.w3.org/2000/svg"><p/><style><g id="x" class="&lt;/style&gt;&lt;img src=x onerror=alert(4)&gt;"/></style></svg>',
        '<svg xmlns="http://www.w3.org/2000/svg"><desc><meta http-equiv="refresh" content="0;url=https://example.org/"/></desc></svg>',
      ];
      return inputs.map(input => {
        const out = ppSanitizeSvg(input);
        const box = document.createElement('div');
        box.innerHTML = out;
        const bad = Array.from(box.querySelectorAll('*')).some(el =>
          Array.from(el.attributes).some(a => /^on/i.test(a.name)) || /^(img|meta)$/i.test(el.localName));
        return bad ? out : null;
      }).filter(Boolean);
    });
    assert.deepEqual(differential, [], 'parser-differential input stayed inert');
    console.log('PASS: diagram selector isolation, styles in defs, CSS animation, reduced motion, repeated rendering, malformed CSS/XML, unsupported-browser fallback and the DOMPurify-less sanitizer.');
  } finally { await browser.close(); }
})().catch(e => {console.error(e);process.exitCode=1;});

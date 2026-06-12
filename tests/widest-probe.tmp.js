const puppeteer = require('puppeteer');
const sleep = ms => new Promise(r=>setTimeout(r,ms));
(async () => {
  const b = await puppeteer.launch({args:['--no-sandbox'], protocolTimeout: 500000});
  const p = await b.newPage();
  await p.setViewport({width:320, height:700, isMobile:true, hasTouch:true, deviceScaleFactor:1});
  const t0 = Date.now();
  await p.goto('https://physproof.thisness.us/awareness', {waitUntil:'domcontentloaded', timeout:90000});
  // poll until MathJax done and responsive
  for (let i=0; i<60; i++) {
    const race = await Promise.race([
      p.evaluate('JSON.stringify({iw: window.innerWidth, dw: document.documentElement.scrollWidth, mjx: document.querySelectorAll("mjx-container").length, done: !!(window.MathJax && MathJax.typesetPromise)})'),
      sleep(8000).then(()=> null)
    ]);
    const t = ((Date.now()-t0)/1000).toFixed(0);
    if (race) {
      const o = JSON.parse(race);
      console.log(`t=${t}s`, race);
      if (o.dw > 330) {
        const wide = await p.evaluate(() => {
          const out = [];
          document.querySelectorAll('mjx-container').forEach((m,i) => {
            const r = m.getBoundingClientRect();
            if (r.width > 320 || r.right > 330) out.push({i, w: Math.round(r.width), right: Math.round(r.right), style: m.getAttribute('style')||'', txt: (m.textContent||'').slice(0,40)});
          });
          const others = [];
          const walk = (el,d) => { if (d>16||others.length>30) return;
            for (const c of el.children) {
              const w = c.getBoundingClientRect().width;
              if (w > 330) { others.push({tag:c.tagName, cls:(c.className+'').slice(0,30), w:Math.round(w), kids:c.children.length, txt:(c.textContent||'').trim().slice(0,50)}); walk(c,d+1); }
            }};
          walk(document.body,0);
          return JSON.stringify({mjxWide: out.slice(0,10), others: others.filter(o=>o.kids===0||o.w>=425).slice(0,15)}, null, 1);
        });
        console.log(wide);
        break;
      }
      if (o.mjx > 0 && i > 6) { console.log('mathjax ran, no widening yet'); }
      await sleep(10000);
    } else {
      console.log(`t=${t}s blocked`);
    }
  }
  await b.close(); process.exit(0);
})().catch(e=>{console.error('ERR', e.message); process.exit(1)});

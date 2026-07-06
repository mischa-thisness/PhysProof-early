// Golden-snapshot harness for renderDetail refactor verification.
// Launches wrangler dev, proxies REAL live API payloads (.work/golden/api-*.json)
// into the local page, renders a fixed diverse node sample, and writes each
// panel's #detail-panel.innerHTML to <outdir>/panel-<id>.html.
// Usage: node .work/panel-snapshot.js <outdir>      (default .work/snap)
const { spawn } = require('child_process');
const http = require('http');
const fs = require('fs');
const path = require('path');
const puppeteer = require('/home/mischa/projects/PhysProof/tests/node_modules/puppeteer');

const ROOT = '/home/mischa/projects/PhysProof';
const OUTDIR = path.join(ROOT, process.argv[2] || '.work/snap');
const GOLDEN = path.join(ROOT, '.work/golden');
const PORT = 8796;
const base = 'http://localhost:' + PORT;

const API = {
  '/api/state': fs.readFileSync(path.join(GOLDEN, 'api-state.json'), 'utf8'),
  '/api/intelligence': fs.readFileSync(path.join(GOLDEN, 'api-intelligence.json'), 'utf8'),
  '/api/references': fs.readFileSync(path.join(GOLDEN, 'api-references.json'), 'utf8'),
  '/api/narratives': fs.readFileSync(path.join(GOLDEN, 'api-narratives.json'), 'utf8'),
};

const SAMPLE = [
  'ym_equations','ym_action','wheeler_thermodynamics','wheeler_catalogue','cross_entropy_kl',
  'source_coding','compact_simple','digital_physics','ym_mass_gap','stones_thm','spectral_measure',
  'physproof_isaware','hille_yosida','it_from_bit','bf_compiler','ovd','wightman','adjoint',
  'spectral_thm','pvm_bridge','unbounded_basic','grand_unification','riemann_hypothesis','offDiagComplexMeasure'
];

function sleep(ms){ return new Promise(r=>setTimeout(r,ms)); }
function ping(url){ return new Promise(res=>{ const q=http.get(url,r=>{r.resume();res(true);}); q.on('error',()=>res(false)); q.setTimeout(2000,()=>{q.destroy();res(false);}); }); }
async function waitSrv(t=45000){ const s=Date.now(); while(Date.now()-s<t){ if(await ping(base+'/')) return; await sleep(800);} throw new Error('server not ready'); }

(async () => {
  fs.mkdirSync(OUTDIR, { recursive: true });
  const wr = spawn('npx', ['wrangler','dev','--port',String(PORT)], { cwd: path.join(ROOT,'dashboard'), stdio:['ignore','ignore','ignore'] });
  let browser;
  try {
    await waitSrv();
    await sleep(1200);
    browser = await puppeteer.launch({ headless:true, args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu'] });
    const page = await browser.newPage();
    const errors=[]; page.on('pageerror',e=>errors.push(String(e)));
    await page.setRequestInterception(true);
    page.on('request', req => {
      const u = req.url();
      if (u.startsWith(base)) {
        const p = u.slice(base.length).split('?')[0];
        if (API[p]) return req.respond({ status:200, contentType:'application/json', body:API[p] });
        if (p.startsWith('/api/')) return req.respond({ status:200, contentType:'application/json', body:'{}' });
        return req.continue();
      }
      // external: block scripts/styles (CDN hang), abort rest
      const rt = req.resourceType();
      if (rt === 'script') return req.respond({ status:200, contentType:'application/javascript', body:'' });
      if (rt === 'stylesheet') return req.respond({ status:200, contentType:'text/css', body:'' });
      return req.abort('blockedbyclient');
    });
    await page.goto(base + '/', { waitUntil:'domcontentloaded', timeout:60000 });
    await sleep(5500);

    const out = await page.evaluate(async (sampleIds) => {
      try { if (typeof loadIntelData === 'function') await loadIntelData(true); } catch(e){}
      try { refData = await (await fetch('/api/references')).json(); } catch(e){}
      try { narrativeData = await (await fetch('/api/narratives')).json(); } catch(e){}
      var res = { nodeCount: (typeof NODES!=='undefined'&&NODES)?NODES.length:0, hasPanel: !!document.getElementById('detail-panel'), panels: {}, missing: [], threw: {} };
      // ALL nodes (complete byte-diff baseline), not just the sample.
      var ids = (typeof NODES!=='undefined'&&NODES) ? NODES.map(function(x){return x.id;}) : sampleIds;
      ids.forEach(function(id){
        if (typeof NODE_MAP==='undefined' || !NODE_MAP[id]) { res.missing.push(id); return; }
        try {
          selectedNode = NODE_MAP[id];
          renderDetail();
          var p = document.getElementById('detail-panel');
          res.panels[id] = p ? p.innerHTML : '(no panel)';
        } catch(e){ res.threw[id] = String(e); }
      });
      return res;
    }, SAMPLE);

    let n=0;
    for (const id of Object.keys(out.panels)) { fs.writeFileSync(path.join(OUTDIR, 'panel-'+id+'.html'), out.panels[id]); n++; }
    console.log('SNAPSHOT', JSON.stringify({ outdir: path.relative(ROOT,OUTDIR), nodeCount: out.nodeCount, hasPanel: out.hasPanel, captured: n, missing: out.missing, threw: out.threw, pageErrors: errors.slice(0,5) }, null, 2));
  } catch(e){
    console.error('SNAPSHOT FAILED:', e.message); process.exitCode=1;
  } finally {
    if(browser) try{ await browser.close(); }catch(e){}
    try{ wr.kill('SIGTERM'); }catch(e){}
    await sleep(400);
  }
})();

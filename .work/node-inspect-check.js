// Focused runtime check of the node-inspect refactor: renders representative
// nodes' detail panels in-browser and asserts the IA tiering + bug fixes + links.
const { spawn } = require('child_process');
const http = require('http');
const puppeteer = require('/home/mischa/projects/PhysProof/tests/node_modules/puppeteer');

const PORT = 8799;
const baseUrl = 'http://localhost:' + PORT;
function sleep(ms){ return new Promise(r=>setTimeout(r,ms)); }
function ping(url){ return new Promise(res=>{ const req=http.get(url,r=>{ r.resume(); res(true); }); req.on('error',()=>res(false)); req.setTimeout(2000,()=>{req.destroy();res(false);}); }); }
async function waitForServer(timeoutMs=40000){ const s=Date.now(); while(Date.now()-s<timeoutMs){ if(await ping(baseUrl+'/')) return true; await sleep(800);} throw new Error('server not ready'); }

(async () => {
  const wr = spawn('npx', ['wrangler','dev','--port',String(PORT)], { cwd:'/home/mischa/projects/PhysProof/dashboard', stdio:['ignore','ignore','pipe'] });
  let wrErr=''; wr.stderr.on('data',c=>{ wrErr+=c.toString(); });
  let browser;
  try {
    await waitForServer(40000);
    await sleep(1500);
    browser = await puppeteer.launch({ headless:'new', args:['--no-sandbox','--disable-setuid-sandbox'] });
    const page = await browser.newPage();
    const errors=[]; page.on('pageerror',e=>errors.push(String(e)));
    await page.goto(baseUrl+'/', { waitUntil:'domcontentloaded', timeout:60000 });
    await sleep(6000);
    const result = await page.evaluate(() => {
      const out={};
      out.hasPanel = !!document.getElementById('detail-panel');
      out.hasNodeMap = (typeof NODE_MAP!=='undefined');
      out.hasRenderDetail = (typeof renderDetail==='function');
      out.nodeCount = (typeof NODES!=='undefined'&&NODES)?NODES.length:0;
      function probe(id){
        if(typeof NODE_MAP==='undefined'||!NODE_MAP[id]) return {id,found:false};
        try{ selectedNode=NODE_MAP[id]; renderDetail(); }catch(e){ return {id,found:true,threw:String(e)}; }
        var p=document.getElementById('detail-panel'); var h=p?p.innerHTML:'';
        return { id, found:true, len:h.length,
          diagnostics: h.indexOf('Diagnostics &amp; metrics')>=0 || h.indexOf('Diagnostics & metrics')>=0,
          malformedTitle: /<div class="detail-section-title"[^>]*>[^<]*" title="/.test(h),
          paperLink: h.indexOf('| paper')>=0 || /doi\.org|philpapers|arxiv/.test(h),
          pillarLink: h.indexOf('Pillar Paper')>=0 || h.indexOf('Signed Riesz Representation')>=0 };
      }
      out.ym = probe('ym_equations');
      out.wheeler = probe('wheeler_thermodynamics');
      out.kl = probe('cross_entropy_kl');
      var sample=[], threw=[], malformed=[], withDiag=0;
      if(typeof NODES!=='undefined'&&NODES){ for(var i=0;i<NODES.length&&sample.length<10;i+=Math.max(1,Math.floor(NODES.length/10))) sample.push(NODES[i].id); }
      sample.forEach(function(id){ var p=probe(id); if(p.threw) threw.push(id+': '+p.threw); if(p.found&&p.malformedTitle) malformed.push(id); if(p.found&&p.diagnostics) withDiag++; });
      out.sampleSize=sample.length; out.sampleThrew=threw; out.sampleMalformed=malformed; out.sampleWithDiagnostics=withDiag;
      return out;
    });
    result.pageErrors=errors;
    console.log('RESULT_JSON_START');
    console.log(JSON.stringify(result,null,2));
    console.log('RESULT_JSON_END');
  } catch(e){
    console.error('CHECK FAILED:', e.message);
    console.error('WRANGLER STDERR (last 600):', wrErr.slice(-600));
    process.exitCode=1;
  } finally {
    if(browser) try{ await browser.close(); }catch(e){}
    try{ wr.kill('SIGTERM'); }catch(e){}
    await sleep(500);
  }
})();

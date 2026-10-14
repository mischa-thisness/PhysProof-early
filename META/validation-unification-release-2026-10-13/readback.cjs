#!/usr/bin/env node
// Read-only public verification. No fixtures, request interception, authentication,
// source changes, build or deployment. Requires tests/node_modules/puppeteer.
const fs = require('node:fs'), path = require('node:path'), crypto = require('node:crypto');
const {createRequire} = require('node:module'), {execFileSync} = require('node:child_process');
const {isDeepStrictEqual: equal} = require('node:util'), zlib = require('node:zlib');
const args = process.argv.slice(2);
function option(key, fallback) { const i = args.indexOf(key); if (i < 0) return fallback; if (!args[i+1] || args[i+1].startsWith('--')) throw Error('Missing '+key); return args[i+1]; }
if (args.includes('--help')) { console.log('node readback.cjs --url https://physproof.thisness.us --root /path/to/release --out /new/output/directory\nRun only after Worker deployment and data synchronization. Output directory must not exist.'); process.exit(0); }
const root = path.resolve(option('--root', path.resolve(__dirname, '../..')));
const base = new URL(option('--url', 'https://physproof.thisness.us'));
if (!['http:', 'https:'].includes(base.protocol) || base.username || base.password) throw Error('Use an HTTP(S) base URL without credentials');
const out = path.resolve(option('--out', path.join(__dirname, 'readback-'+new Date().toISOString().replace(/[:.]/g,'-'))));
fs.mkdirSync(out); // Exclusive creation prevents overwriting any historical receipt.
const git = (...a) => execFileSync('git', a, {cwd: root, encoding:'utf8'}).trim();
const sha = b => crypto.createHash('sha256').update(b).digest('hex');
const snapshot = new Map(), receipt = {started_at:new Date().toISOString(), root, origin:base.origin, head:git('rev-parse','HEAD'), checks:[], pages:[], responses:[], screenshots:[], limits:['Public content and synchronized data identity are checked; this is not an independent provider Worker-version attestation.','No Lean replay is performed by readback. The full build remains separate evidence.']};
function check(ok, label, details) { receipt.checks.push({ok:!!ok,label,...(details===undefined?{}:{details})}); console.log((ok?'PASS ':'FAIL ')+label); if (!ok) throw Error(label); }
function local(name) { if (!snapshot.has(name)) snapshot.set(name,fs.readFileSync(path.join(root,name))); return snapshot.get(name); }
const json = name => JSON.parse(local(name));
function url(route) { const u = new URL(route,base.origin); u.searchParams.set('_readback',Date.now().toString()); return u.href; }
async function get(route) { const response = await fetch(url(route), {headers:{'Cache-Control':'no-cache'},signal:AbortSignal.timeout(45000)}); const b = Buffer.from(await response.arrayBuffer()); receipt.responses.push({route,status:response.status,sha256:sha(b),bytes:b.length}); check(response.status===200,'HTTP 200 '+route); return b; }
const sources = ['PhysProof/Physics/Quantum/HOMMeasurementBridge.lean','PhysProof/Validation/Unified.lean'];
let browser;
async function pageCase(label, route, width, fn) {
  const page = await browser.newPage(), record = {label,route,width,page_errors:[]}; receipt.pages.push(record);
  page.on('pageerror',e=>record.page_errors.push(e.message));
  try {
    await page.setCacheEnabled(false); await page.setExtraHTTPHeaders({'Cache-Control':'no-cache'});
    await page.setViewport({width,height:1000,isMobile:width===390,hasTouch:width===390});
    const response = await page.goto(url(route),{waitUntil:'domcontentloaded',timeout:60000});
    check(response.status()===200,label+' page loads'); await fn(page,record);
    const file = label+'.png'; await page.screenshot({path:path.join(out,file)}); receipt.screenshots.push(file);
    check(record.page_errors.length===0,label+' has no uncaught page errors',record.page_errors);
  } finally { await page.close(); }
}
(async()=>{
  try {
    const catalogue = json('dashboard/src/data/unified-validation.json');
    const live = JSON.parse(await get('/api/unified-validation'));
    check(equal(live,catalogue),'Live catalogue equals local release JSON');
    check(live.hub.name==='PhysProof.unified_validation_with_quantum_protocols','Catalogue hub is the checked quantum-protocol aggregate');
    check(live.counts.rows===live.rows.length && live.counts.reviewed===live.rows.filter(r=>r.review_status==='reviewed_bound').length && live.counts.source_audited===live.rows.filter(r=>r.evidence_audit?.current).length,'Catalogue counts match rows',live.counts);
    check(live.verification.local_build===true,'Catalogue records a local build');
    receipt.catalogue={sha256:sha(local('dashboard/src/data/unified-validation.json')),hub:live.hub,counts:live.counts,verification:live.verification};
    const stateResponse = JSON.parse(await get('/api/state?include=')), state = stateResponse.state;
    const intelligence = JSON.parse(await get('/api/intelligence'));
    const record = json('.dashboard-last-sync.json');
    const shipped = JSON.parse(zlib.gunzipSync(local('.dashboard-last-payload.json.gz')));
    const publish = state.sorry_db.publish;
    check(equal(publish,intelligence.publish) && equal(publish,shipped.sorry_db.publish) && equal(publish,shipped.intelligence.publish),'Public publish identity equals exact saved shipped payload');
    check(publish.git_hash_full===receipt.head && record.git_hash_full===receipt.head && publish.nonce===record.nonce,'Public commit and nonce match local ship record');
    check(publish.physproof_tree===git('rev-parse','HEAD:PhysProof') && publish.physproof_root===git('rev-parse','HEAD:PhysProof.lean') && publish.source_dirty===false && publish.tree_dirty===false,'Published Lean tree and root are exact and clean');
    check(state.build_status==='clean' && shipped.build_status===state.build_status,'Live full-build status matches shipped clean status');
    const build = json('.build-status.json');
    check(build.state==='passed' && build.exit_code===0 && build.target==='' && build.inputs_unchanged===true,'Local wrapper receipt is a successful unchanged full build');
    receipt.build={state:state.build_status,local:build,publish};
    for (const source of sources) check((await get('/api/file?path='+encodeURIComponent(source))).equals(local(source)),'Exact live Lean source '+source,{sha256:sha(local(source))});
    check(local(sources[0]).toString().includes('theorem operational_visibility') && local(sources[1]).toString().includes('theorem unified_validation_with_quantum_protocols'),'Expected bridge and aggregate declarations present');
    const paperHTML = local('Papers/validation-as-proof/index.html').toString();
    const puppeteer = createRequire(path.join(root,'tests/package.json'))('puppeteer');
    browser = await puppeteer.launch({headless:true,executablePath:process.env.PUPPETEER_EXECUTABLE_PATH,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--use-gl=swiftshader']});
    receipt.browser=await browser.version();
    for (const width of [1440,390]) {
      await pageCase('catalogue-'+width,'/validation',width,async(page,r)=>{
        await page.waitForFunction(()=>document.querySelector('#uv-total')?.textContent?.trim()!=='—' && document.querySelector('#uv-theorem')?.href.includes('Unified.lean'),{timeout:45000});
        r.rendered=await page.evaluate(()=>({total:document.querySelector('#uv-total').textContent,reviewed:document.querySelector('#uv-reviewed').textContent,registered:document.querySelector('#uv-registered').textContent,href:document.querySelector('#uv-theorem').href,scope:document.querySelector('#uv-scope').textContent,width:document.documentElement.scrollWidth,viewport:innerWidth}));
        check(Number(r.rendered.total)===live.counts.rows && Number(r.rendered.reviewed)===live.counts.reviewed && Number(r.rendered.registered)===live.counts.registered,'Rendered catalogue counts '+width,r.rendered);
        check(r.rendered.width<=r.rendered.viewport+1,'Catalogue has no horizontal page overflow '+width);
      });
      await pageCase('paper-'+width,'/validation-as-proof',width,async(page,r)=>{
        await page.waitForSelector('#vp-bridge-progress',{visible:true,timeout:45000});
        r.paper=await page.evaluate(html=>{
          const parsed=new DOMParser().parseFromString(html,'text/html'), norm=s=>s.replace(/\s+/g,' ').trim();
          const el=document.querySelector('#unification'), expected=parsed.querySelector('#unification');
          return {sameMilestone:!!expected&&norm(el.textContent)===norm(expected.textContent),progress:document.querySelector('#vp-bridge-progress').textContent,connections:el.querySelectorAll('.vp-connection').length,links:[...el.querySelectorAll('a[data-lean-file]')].map(a=>a.dataset.leanFile),text:el.textContent,width:document.documentElement.scrollWidth,viewport:innerWidth};
        },paperHTML);
        check(r.paper.sameMilestone,'Standalone milestone prose equals canonical HTML '+width);
        check(/checked|established|proved/i.test(r.paper.progress) && !/in progress|work target until/i.test(r.paper.progress),'Standalone bridge milestone is checked '+width,r.paper.progress);
        check(sources.every(s=>r.paper.links.includes(s)) && r.paper.connections===6,'Standalone six connections and checked source links '+width);
        check(/calibrat/i.test(r.paper.text) && ['Open: share the physical inputs.', 'Open: certify executable predictions.', 'Open: test the common account.'].every(label=>r.paper.text.includes(label)) && /recorded HOM observations remain unreviewed/i.test(r.paper.text),'Standalone preserves calibration, breadth and observation limits '+width);
        check(r.paper.width<=r.paper.viewport+1,'Standalone paper has no horizontal overflow '+width);
        await page.$eval('#vp-bridge-progress',e=>e.scrollIntoView({block:'center'}));
      });
      await pageCase('modal-'+width,'/',width,async(page,r)=>{
        const trigger='#stats-inline .pp-stat-clickable[onclick*="validation"]';
        await page.waitForSelector(trigger,{timeout:45000});
        const toggle=await page.$('#stats-toggle-btn'); if(toggle && await toggle.isVisible()) await toggle.click();
        await page.waitForSelector(trigger,{visible:true,timeout:20000});
        r.header=await page.$eval(trigger,e=>({text:e.innerText,title:e.title,width:document.documentElement.scrollWidth,viewport:innerWidth}));
        check(r.header.text.includes(String(live.counts.rows)),'Actual header empirical count '+width,r.header);
        await page.click(trigger);
        await page.waitForSelector('#validation-modal .ev-unification',{visible:true,timeout:45000});
        await page.waitForFunction(()=>document.querySelectorAll('[data-ev-unification-count]').length===3,{timeout:45000});
        r.modal=await page.evaluate(()=>({counts:Object.fromEntries([...document.querySelectorAll('[data-ev-unification-count]')].map(e=>[e.dataset.evUnificationCount,e.textContent])),connections:document.querySelectorAll('[data-ev-connection]').length,next:document.querySelector('.ev-unification-next').textContent,text:document.querySelector('.ev-unification').textContent,overflow:[...document.querySelectorAll('#validation-modal .modal-content,.ev-unification')].some(e=>e.scrollWidth>e.clientWidth+1)}));
        check(Number(r.modal.counts.records)===live.counts.rows && Number(r.modal.counts.reviewed)===live.counts.reviewed && Number(r.modal.counts.audited)===live.counts.source_audited,'Modal counts equal catalogue '+width,r.modal.counts);
        check(r.modal.connections===6 && /Checked finite-model progress/.test(r.modal.next),'Modal shows six connections and checked milestone '+width,r.modal.next);
        check(/Calibrating shared parameters and connecting the other physical domains remain open/.test(r.modal.next) && /observed windows remain unreviewed/.test(r.modal.text),'Modal preserves physical breadth and observed-window limits '+width);
        check(!r.modal.overflow && r.header.width<=r.header.viewport+1,'Header and modal fit viewport '+width);
        const summary='[data-ev-connection="quantum"] summary'; await page.$eval(summary,e=>e.scrollIntoView({block:'center'}));
        if(width===390) await page.tap(summary); else {await page.focus(summary);await page.keyboard.press('Space');}
        check(await page.$eval('[data-ev-connection="quantum"]',e=>e.open),'Quantum connection opens with '+(width===390?'touch':'keyboard'));
        for(const source of sources) {
          const selector='[data-ev-connection="quantum"] nav a[href="/?file='+encodeURIComponent(source)+'"]';
          await page.waitForSelector(selector,{visible:true});
          const popupPromise=new Promise((resolve,reject)=>{const timer=setTimeout(()=>reject(Error('Source popup timeout')),20000);page.once('popup',p=>{clearTimeout(timer);resolve(p);});});
          await page.click(selector); const popup=await popupPromise;
          try {await popup.waitForFunction(()=>!!document.querySelector('#lean-file-body')?.getAttribute('data-raw'),{timeout:45000});const raw=await popup.$eval('#lean-file-body',e=>e.getAttribute('data-raw'));check(Buffer.from(raw).equals(local(source)),'Actual modal source viewer equals release bytes '+width+' '+source);}
          finally {await popup.close();await page.bringToFront();}
        }
        await page.$eval('.ev-unification-next',e=>e.scrollIntoView({block:'center'}));
      });
    }
    check(git('rev-parse','HEAD')===receipt.head,'Release HEAD stayed unchanged during readback');
    for(const [name,bytes] of snapshot) check(fs.readFileSync(path.join(root,name)).equals(bytes),'Local reference stable '+name);
    receipt.status='PASS';
  } catch(error) { receipt.status='FAIL';receipt.error=error.stack;console.error(error.message);process.exitCode=1; }
  finally { if(browser) await browser.close();receipt.finished_at=new Date().toISOString();fs.writeFileSync(path.join(out,'receipt.json'),JSON.stringify(receipt,null,2)+'\n',{flag:'wx'});console.log(receipt.status+': '+path.join(out,'receipt.json')); }
})();

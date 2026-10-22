// Real local Worker/actual snapshot data checks: no API interception or fabricated counts.
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto'),assert=require('node:assert/strict');
const root=path.resolve(process.argv[2]),out=path.resolve(process.argv[3]),base=process.argv[4]||'http://127.0.0.1:8804';
const puppeteer=require(path.join(root,'tests/node_modules/puppeteer'));
const expected=JSON.parse(fs.readFileSync(path.join(__dirname,process.env.PHYSPROOF_BUILD_SNAPSHOT||'snapshot-before03.json'),'utf8')).source_commit;
const receiptName=process.env.PHYSPROOF_BUILD_RECEIPT||'full-build03-result.json';
const receipt=JSON.parse(fs.readFileSync(path.join(__dirname,receiptName),'utf8'));
assert.equal(receipt.revision,expected,'Receipt and source snapshot must agree');
const expectedAtlas=JSON.parse(fs.readFileSync(path.join(root,'.proof-atlas/manifest.json'),'utf8')).hash;
const stateRevision=process.env.PHYSPROOF_EXPECTED_PUBLISH_REVISION||expected;
const targets=[
 ['G₂','PhysProof/Algebra/LieGroup/SOConnectivity.lean'],
 ['instGroupG₂','PhysProof/Algebra/LieGroup/SOConnectivity.lean'],
 ['instTopologicalSpaceG₂','PhysProof/Algebra/LieGroup/SOConnectivity.lean'],
 ['Spin10','PhysProof/Physics/GUT/Spin10Model.lean'],
 ['Spin10.instGroup','PhysProof/Physics/GUT/Spin10Model.lean'],
 ['Spin10.instTopologicalSpace','PhysProof/Physics/GUT/Spin10Model.lean'],
 ['freeScalarField_poincareRep_mul_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_poincareRep_domain_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_poincareRep_unitary_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_energyMomentumOp_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_translations_generated_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_vacuum_unique_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_poincareRep_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_vacuum_invariant_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean'],
 ['freeScalarField_covariance_axiom','PhysProof/Physics/QFT/FreeField/ScalarField.lean']
];
const report={source_commit:expected,checked_utc:new Date().toISOString(),origin:base,api_interception:false,assertions:[],targets:[],page_errors:[],console_errors:[]};
const check=(name,ok,detail)=>{report.assertions.push({name,ok,detail});console.log(`${ok?'PASS':'FAIL'} ${name}`);assert(ok,detail||name);};
const digest=x=>crypto.createHash('sha256').update(x).digest('hex');
(async()=>{
 const intel=await (await fetch(base+'/api/intelligence')).json();
 check('actual intelligence contains109 axioms',intel.axioms?.length===109,JSON.stringify({count:intel.axioms?.length}));
 for(const required of ['instCompactSimpleLieGroupG₂','Spin10.instCompactSimpleLieGroup'])check(required+' remains an axiom',intel.axioms.some(a=>(a.name||'').endsWith(required)));
 for(const name of ['freeScalarField_jointSpectralMeasure_axiom','freeScalarField_spectralCondition_axiom','freeScalarField_locality_axiom'])check(name+' remains explicit',intel.axioms.some(a=>a.name===name||(a.name||'').endsWith('.'+name)));
 check('Scalar axiom ledger contains exactly three surviving assumptions',intel.axioms.filter(a=>a.file==='PhysProof/Physics/QFT/FreeField/ScalarField.lean').length===3);
 for(const [name] of targets)check(name+' absent from axiom ledger',!intel.axioms.some(a=>a.name===name||(a.name||'').endsWith('.'+name)));
 const stateEnvelope=await(await fetch(base+'/api/state?include=')).json();
 const state=stateEnvelope.state;
 report.state_identity={git_hash:state.git_hash,build_status:state.build_status,publish:state.sorry_db?.publish};
 check('state reports actual clean build',state.build_status==='clean',state.build_status);
 check('state reports exact candidate revision',typeof state.git_hash==='string'&&state.git_hash.length>=7&&stateRevision.startsWith(state.git_hash),state.git_hash);
 for(const [name,file] of targets){
  const source=fs.readFileSync(path.join(root,file),'utf8');
  const kind=['freeScalarField_energyMomentumOp_axiom','freeScalarField_poincareRep_axiom'].includes(name)?'def':name.startsWith('freeScalarField_')?'theorem':'def';
  const pure=true; // All fifteen replacements now have only standard logical dependencies.
  const line=source.split('\n').findIndex(x=>x.includes(kind+' '+name+' '))+1;
  check(name+' has its expected declaration kind in source',line>0);
  const served=await(await fetch(base+'/api/file?path='+encodeURIComponent(file))).text();
  check(name+' served source matches exact candidate',digest(served)===digest(source));
  report.targets.push({name,file,line,kind,pure,source_sha256:digest(source)});
 }
 const env={...process.env};delete env.VK_LOADER_DRIVERS_SELECT;delete env.VK_LOADER_DRIVERS_DISABLE;
 const opts={headless:true,args:['--no-sandbox','--disable-dev-shm-usage','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader'],env,protocolTimeout:120000};
 if(!fs.existsSync(puppeteer.executablePath()))opts.executablePath=puppeteer.executablePath('chrome');
 const browser=await puppeteer.launch(opts);
 try{
  const page=await browser.newPage();await page.setViewport({width:1600,height:1050});
  page.on('pageerror',e=>report.page_errors.push(String(e)));
  page.on('console',m=>{if(m.type()==='error')report.console_errors.push(m.text());});
  await page.goto(base+'/',{waitUntil:'networkidle2',timeout:120000});
  await page.waitForFunction(()=>Array.from(document.querySelectorAll('.pp-stat')).some(e=>e.querySelector('.pp-stat-label')?.textContent==='axioms'&&Number(e.querySelector('.pp-stat-value')?.textContent.trim().match(/^\d+/)?.[0])===109),{timeout:60000});
  report.axiom_pill=await page.evaluate(()=>Array.from(document.querySelectorAll('.pp-stat')).find(e=>e.querySelector('.pp-stat-label')?.textContent==='axioms').innerText);
  check('visible axiom pill displays109',report.axiom_pill.includes('109'));
  await page.screenshot({path:path.join(out,'fifteen-real-dashboard.png'),fullPage:false});
  report.surface_receipt=await page.evaluate(()=>surfaceReceipt);
  check('browser bundle selects current verified receipt',report.surface_receipt.verified===true&&report.surface_receipt.revision===expected,JSON.stringify(report.surface_receipt));
  check('browser receipt matches selected evidence in every field',report.surface_receipt.checked_at===receipt.checked_at&&report.surface_receipt.scope===receipt.scope&&report.surface_receipt.receipt==='https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/META/axiom-main-release-2026-10-22/'+receiptName,JSON.stringify(report.surface_receipt));
  await page.evaluate(()=>openSurfaceDialog('itfrombit-tooltip'));
  await page.waitForSelector('#itfrombit-tooltip',{visible:true});
  report.surface_dialog=await page.$eval('#itfrombit-content',e=>e.innerText);
  check('visible receipt dialog names exact local build',report.surface_dialog.includes('Build checked')&&report.surface_dialog.includes(expected.slice(0,12))&&report.surface_dialog.includes('not independent clean kernel replay'));
  await page.screenshot({path:path.join(out,'fifteen-build-receipt-dialog.png'),fullPage:false});
  await page.click('#itfrombit-close');
  await page.evaluate(()=>showStatTip('axioms'));
  await page.waitForSelector('#axiom-ledger-modal-body');
  report.axiom_ledger_text=await page.$eval('#axiom-ledger-modal-body',e=>e.innerText);
  check('ledger modal rendered actual axioms',report.axiom_ledger_text.includes('109'));
  await page.screenshot({path:path.join(out,'fifteen-real-axiom-ledger.png'),fullPage:false});
  await page.goto(base+'/atlas',{waitUntil:'networkidle2',timeout:120000});
  await page.waitForFunction(()=>window.__atlas?.atlas,{timeout:60000});
  await page.evaluate(()=>window.__atlas.ready);
  report.atlas=await page.evaluate(()=>({hash:window.__atlas.atlas.manifest.hash,gl:window.__atlas.debug.gl,errors:window.__atlas.debug.errors,N:window.__atlas.atlas.N,hasInspector:typeof window.__atlas.debug.focusNode==='function'}));
  check('actual Atlas graph loaded with inspector',report.atlas.N>1000&&report.atlas.hasInspector,JSON.stringify(report.atlas));
  check('Atlas renders WebGL2 without runtime errors',report.atlas.gl==='webgl2'&&report.atlas.errors.length===0,JSON.stringify(report.atlas));
  check('Atlas manifest matches exact locally validated graph',report.atlas.hash===expectedAtlas,JSON.stringify({actual:report.atlas.hash,expected:expectedAtlas}));
  await page.screenshot({path:path.join(out,'fifteen-real-atlas.png'),fullPage:false});
  for(const target of report.targets){
   const row=await page.evaluate(name=>{
    const a=window.__atlas.atlas;const hits=Array.from(a.byName.entries()).filter(([n])=>n===name||n.endsWith('.'+name));
    if(hits.length!==1)return{hits:hits.length};const [fullName,index]=hits[0];
    window.__atlas.debug.focusNode(index,{fly:false});
    return{hits:1,fullName,index,kind:a.S.KIND[index],status:a.S.STAT[index],trust:a.S.TRST[index],line:a.S.LINE[index]};
   },target.name);
   check(target.name+' Atlas has expected kind',row.hits===1&&row.kind===(target.kind==='def'?2:0),JSON.stringify(row));
   check(target.name+' Atlas source line matches',row.line===target.line,JSON.stringify(row));
   check(target.name+' Atlas retains correct dependency classification',target.pure?row.trust===0:row.trust>0,JSON.stringify(row));
   check(target.name+' Atlas has the proved declaration status',row.status===(target.kind==='def'?10:9),JSON.stringify(row));
   await page.waitForFunction(name=>document.querySelector('#atlas-inspect')?.textContent.includes(name),{timeout:30000},target.name);
   target.atlas={...row,inspector_text:await page.$eval('#atlas-inspect',e=>e.innerText)};
   await page.screenshot({path:path.join(out,'fifteen-atlas-'+target.name+'.png'),fullPage:false});
   await page.evaluate((file,line)=>window.PPLeanRefs.open(file,line),target.file,target.line);
   await page.waitForFunction(t=>document.querySelector('.lrv-hit')?.textContent.includes(t.kind+' '+t.name),{timeout:30000},target);
   target.source_viewer_line=await page.$eval('.lrv-hit',e=>e.innerText);
   check(target.name+' source viewer displays correct declaration',target.source_viewer_line.includes(target.kind+' '+target.name));
   await page.screenshot({path:path.join(out,'fifteen-source-'+target.name+'.png'),fullPage:false});
   await page.click('.lrv-close');
  }
  check('no uncaught browser exceptions',report.page_errors.length===0,JSON.stringify(report.page_errors));
 }finally{await browser.close();}
 report.pass=true;
})().catch(e=>{report.pass=false;report.error=String(e.stack||e);console.error(report.error);process.exitCode=1;}).finally(()=>fs.writeFileSync(path.join(out,'fifteen-browser-check.json'),JSON.stringify(report,null,2)+'\n'));

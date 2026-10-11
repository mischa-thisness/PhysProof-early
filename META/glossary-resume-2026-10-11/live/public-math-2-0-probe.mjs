#!/usr/bin/env node
// Real published paper; GET/HEAD requests only, no mocked responses.
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
const here=path.dirname(fileURLToPath(import.meta.url));
const out=path.join(here,'math-2-0');
if(fs.existsSync(path.join(out,'result.json')))throw new Error('Receipt already exists');
fs.mkdirSync(out,{recursive:true});
const require=createRequire(import.meta.url);
const {chromium}=require(process.env.PHYSPROOF_PLAYWRIGHT_PATH || '/home/mischa/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const executablePath=[chromium.executablePath(),'/home/mischa/.cache/ms-playwright/chromium-1217/chrome-linux64/chrome'].find(p=>fs.existsSync(p));
const result={started_at:new Date().toISOString(),url:'https://physproof.thisness.us/math-2-0',request_methods:['GET','HEAD'],api_mocks:false,views:[],errors:[]};
let browser;
try{
 browser=await chromium.launch({executablePath,headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage']});
 for(const viewport of [{width:1440,height:1000},{width:390,height:844}]){
  const mobile=viewport.width<600;
  const context=await browser.newContext({viewport,isMobile:mobile,hasTouch:mobile,reducedMotion:'reduce'});
  await context.route('**/*',route=>['GET','HEAD'].includes(route.request().method())?route.continue():route.abort());
  const page=await context.newPage();page.on('pageerror',e=>result.errors.push(String(e)));
  await page.goto(result.url,{waitUntil:'networkidle',timeout:60000});
  await page.waitForFunction(()=>window.PPGlossary?.pending===0);
  const terms=page.locator('p [data-pp-glossary]');let trigger;
  for(let i=0;i<await terms.count();i++)if(await terms.nth(i).isVisible()){trigger=terms.nth(i);break;}
  if(!trigger)throw new Error('No annotated term in actual Math 2.0 paragraphs');
  const view={viewport,term:await trigger.evaluate(n=>({id:n.dataset.ppGlossary,text:n.textContent,paragraph:n.closest('p').textContent})),loader_count:await page.locator('script[src="/glossary-tooltips.js"]').count()};
  await trigger.evaluate(n=>n.scrollIntoView({behavior:'instant',block:'center'}));
  if(mobile)await trigger.tap();else await trigger.hover();
  const popup=page.locator('#pp-glossary-popup');await popup.waitFor({state:'visible'});
  view.popup=await popup.evaluate(n=>{const r=n.getBoundingClientRect();return {text:n.textContent,x:r.x,y:r.y,width:r.width,height:r.height,fits:r.left>=0&&r.right<=innerWidth+1&&r.top>=0&&r.bottom<=innerHeight+1};});
  if(!view.popup.fits||view.loader_count!==1)throw new Error('Popup bounds or duplicate loader regression');
  await page.screenshot({path:path.join(out,'popup-'+viewport.width+'.png')});result.views.push(view);
  await page.keyboard.press('Escape');await context.close();
 }
}catch(error){result.errors.push(String(error.stack||error));}
finally{if(browser)await browser.close();result.status=result.errors.length?'FAIL':'PASS';result.finished_at=new Date().toISOString();fs.writeFileSync(path.join(out,'result.json'),JSON.stringify(result,null,2)+'\n');console.log(JSON.stringify(result,null,2));if(result.errors.length)process.exitCode=1;}

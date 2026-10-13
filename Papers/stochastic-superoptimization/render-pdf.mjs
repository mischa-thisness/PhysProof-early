// Print the reviewed self-contained reading edition with the repository browser runtime.
import {createRequire} from 'node:module';
import {fileURLToPath, pathToFileURL} from 'node:url';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const require = createRequire(new URL('../../tests/dashboard-smoke.js',import.meta.url));
const puppeteer = require('puppeteer');
const paper = path.dirname(fileURLToPath(import.meta.url));
execFileSync('python3',[path.join(paper,'build.py'),'--rendering-pdf'],{stdio:'inherit'});
const config = puppeteer.default?.configuration || {};
const launch = {headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu','--use-gl=swiftshader']};
if (!process.env.PUPPETEER_EXECUTABLE_PATH && !config.executablePath && config.defaultBrowser==='chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) launch.executablePath=puppeteer.executablePath('chrome');
const browser = await puppeteer.launch(launch);
try {
  const page=await browser.newPage();
  const errors=[];page.on('pageerror',error=>errors.push(error.message));
  await page.goto(pathToFileURL(path.join(paper,'index.html')).href,{waitUntil:'load'});
  await page.evaluate(()=>document.fonts.ready);
  if(errors.length) throw new Error(errors.join('\n'));
  await page.evaluate(() => {
    for (const link of document.querySelectorAll('a[href]')) {
      const href=link.getAttribute('href');
      if (href && !href.startsWith('#')) link.href=new URL(href,'https://physproof.thisness.us/stochastic-superoptimization').href;
    }
  });
  await page.emulateMediaType('print');
  const pdfPath=path.join(paper,'paper.pdf');
  await page.pdf({path:pdfPath,format:'A4',preferCSSPageSize:true,printBackground:true,displayHeaderFooter:true,
    headerTemplate:'<div></div>',
    footerTemplate:'<div style="font-size:8px;width:100%;padding:0 17mm;color:#566466;display:flex;justify-content:space-between"><span>Let Search Wander · PhysProof · Research manuscript</span><span><span class="pageNumber"></span> / <span class="totalPages"></span></span></div>'});
  const hash=p=>crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
  const receipt={generated_at:new Date().toISOString(),html_sha256:hash(path.join(paper,'index.html')),manuscript_sha256:hash(path.join(paper,'paper.md')),renderer_sha256:hash(fileURLToPath(import.meta.url)),pdf_sha256:hash(pdfPath),browser:await browser.version(),method:'Chromium print of scientific manuscript with static NOT walkthrough and canonical HTTPS navigation. Interactive controls and optional plain-language guide are omitted from print; guide is separately downloadable. Self-contained HTML; no experiment data generated.'};
  fs.writeFileSync(path.join(paper,'pdf-receipt.json'),JSON.stringify(receipt,null,2)+'\n');
  console.log('Created '+pdfPath);
} finally {await browser.close();}

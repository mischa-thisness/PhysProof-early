import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { execFileSync } from 'node:child_process';
import puppeteer from 'puppeteer';
import { fileURLToPath } from 'node:url';
import { RESEARCH_EXPLAINERS_JS } from '../dashboard/src/html/research-explainers.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const context = vm.createContext({});
vm.runInContext(RESEARCH_EXPLAINERS_JS, context);
const items = JSON.parse(JSON.stringify(context.PP_RESEARCH_EXPLAINERS));
const outputArg = process.argv.indexOf('--out');
const output = outputArg >= 0 ? path.resolve(process.argv[outputArg + 1]) : null;
if (output) fs.mkdirSync(output, { recursive: true });
let checks = 0;
const check = (name, run) => { run(); checks++; console.log('PASS ' + name); };

check('runtime fragment contains an attributed array, not an inline-script escape', () => {
  assert.equal(items.length, 3);
  assert.doesNotMatch(RESEARCH_EXPLAINERS_JS, /<\/script|<svg/i);
  assert.equal(new Set(items.map(item => item.id)).size, items.length);
});
for (const item of items) {
  check(item.id + ': concise content, current attribution, valid local sources', () => {
    assert.equal(item.author, 'Codex');
    assert.ok(Number.isFinite(Date.parse(item.recorded_at)));
    assert.ok(Date.parse(item.recorded_at) <= Date.now());
    assert.deepEqual(item.session_ids, ['1031']);
    assert.ok(item.investigation_ids.length > 0);
    for (const key of ['title','question','summary','mechanism','why','limitation']) {
      assert.equal(typeof item[key], 'string');
      assert.ok(item[key].trim().length > 0);
      assert.doesNotMatch(item[key], /<[^>]*>/);
    }
    assert.ok(item.summary.length <= 450, 'opening stays short');
    const prose = [item.title,item.question,item.summary,item.mechanism,item.why,item.limitation,item.analogy.text,item.analogy.breaks,...item.steps.flatMap(step=>[step.label,step.text])].join(' ');
    assert.ok(prose.split(/\s+/).length <= 300, 'whole explanation stays short');
    assert.equal(item.steps.length, 3);
    const plg = JSON.parse(execFileSync('python3',['-c','import json,sys; from scripts.plg_lib import validate_plg; print(json.dumps(validate_plg(json.load(sys.stdin))))'],{cwd:root,input:JSON.stringify(item.analogy),encoding:'utf8'}));
    assert.deepEqual(plg,[true,[]], 'shared plain-language validation');
    assert.ok(item.analogy.text && item.analogy.breaks);
    assert.ok(item.sources.length >= 2);
    for (const source of item.sources) {
      assert.match(source.path, /^(PhysProof|META)\/[\w./-]+\.(lean|md)$/);
      assert.ok(!source.path.split('/').includes('..'));
      assert.ok(fs.statSync(path.join(root,source.path)).isFile());
      assert.ok(source.label);
    }
  });
}
check('attainment explanation preserves the explicit closedness condition', () => {
  const source = fs.readFileSync(path.join(root,items[0].sources[0].path),'utf8');
  assert.match(source, /theorem all_targets_have_local_minimizer_iff_isClosed/);
  assert.match(source, /IsClosed \(feasibleImages m hm K n\)/);
  assert.match(source, /theorem rankOne_vacuum_image/);
  assert.match(items[0].limitation, /Positive-budget closedness is not established/);
  assert.doesNotMatch(JSON.stringify(items[0]), /scalarOptimizer|AttainsBestError/);
});
check('remote-box explanation preserves the positive floor and quantifier direction', () => {
  const obstruction = fs.readFileSync(path.join(root,items[1].sources[0].path),'utf8');
  const growing = fs.readFileSync(path.join(root,items[1].sources[1].path),'utf8');
  assert.match(obstruction, /theorem remote_box_norm_cost_lower_bound/);
  assert.match(obstruction, /\(A : regionAlgebra m hm box\) \(D : Op m hm\)/);
  assert.match(growing, /∀ᶠ L : ℝ in atTop, ∀ B : regionAlgebra m hm \(translatedBox L\)/);
  assert.match(growing, /‖vacuumCovariance m hm A D‖ \/ \(2 \* ‖\(A : Op m hm\)‖\)/);
  assert.match(growing, /theorem critical_budget_not_tendsto_zero/);
  assert.match(items[1].summary, /δ = c\/\(2‖A‖\)/);
  assert.match(items[1].summary, /mass m > 0/);
  assert.match(items[1].summary, /nonnegative budget/);
  assert.match(items[1].limitation, /not error → 1/);
  assert.match(items[1].limitation, /Operator norm is not energy/);
});
check('grid explanation keeps purity, row/column conditions and boundary square', () => {
  const source = fs.readFileSync(path.join(root,items[2].sources[0].path),'utf8');
  assert.match(source, /theorem mutualInformation_compl_right_le_half_log_boundary_sq_of_everyLine/);
  assert.match(source, /\(hΩ : ‖Ω‖ = 1\)/);
  assert.match(source, /mutualInformation Ω A Aᶜ ≤ \(Real.log q \/ 2\) \* boundary A \^ 2/);
  assert.match(items[2].summary, /normalized pure state/);
  assert.match(items[2].summary, /meets every row and column/);
  assert.match(items[2].limitation, /does not establish.*linear area-law/);
});

const browser = await puppeteer.launch({headless:true,args:['--no-sandbox','--disable-setuid-sandbox','--disable-dev-shm-usage','--disable-gpu']});
const geometry = [];
try {
  const page = await browser.newPage();
  const requests = [];
  await page.setRequestInterception(true);
  page.on('request',request=>{requests.push(request.url());request.abort();});
  for (const variant of ['svg','svg_mobile']) {
    const width = variant === 'svg' ? 720 : 360;
    await page.setViewport({width:width+32,height:1800,deviceScaleFactor:1});
    await page.setContent('<style>body{margin:16px;background:#edf4f5}figure{margin:0 0 16px}svg{display:block;width:100%;height:auto}</style>' + items.map(item=>'<figure>'+item[variant]+'</figure>').join(''));
    const report = await page.evaluate(() => {
      const luminance = color => {
        const m=color.match(/[\d.]+/g).slice(0,3).map(Number).map(x=>x/255).map(x=>x<=0.04045?x/12.92:((x+0.055)/1.055)**2.4);
        return .2126*m[0]+.7152*m[1]+.0722*m[2];
      };
      return [...document.querySelectorAll('svg')].map(svg=>{
        const doc=new DOMParser().parseFromString(svg.outerHTML,'image/svg+xml');
        const view=svg.viewBox.baseVal;
        const text=[...svg.querySelectorAll('text')].map(t=>{
          const b=t.getBBox(); const style=getComputedStyle(t); const ink=luminance(style.fill);
          // All text is on one of these explicit plates.
          const contrasts=['rgb(16,37,46)','rgb(23,62,67)','rgb(62,53,40)'].map(bg=>{const paper=luminance(bg);return (Math.max(ink,paper)+.05)/(Math.min(ink,paper)+.05);});
          return {text:t.textContent,x:b.x,y:b.y,width:b.width,height:b.height,size:parseFloat(style.fontSize),contrast:Math.min(...contrasts)};
        });
        const badNodes=[...svg.querySelectorAll('*')].filter(n=>/^(script|foreignObject|image|use|iframe)$/i.test(n.tagName)||[...n.attributes].some(a=>/^on/i.test(a.name)||/href/i.test(a.name))).map(n=>n.tagName);
        const layout=[...svg.childNodes].filter(n=>n.nodeType===Node.COMMENT_NODE).map(n=>n.textContent).join('\n');
        return {title:svg.querySelector('title')?.textContent,description:svg.querySelector('desc')?.textContent,parseError:!!doc.querySelector('parsererror'),width:view.width,height:view.height,text,badNodes,layout};
      });
    });
    for (const [index,svg] of report.entries()) {
      check(items[index].id + ': ' + variant + ' safe, readable SVG geometry', () => {
        assert.equal(svg.parseError,false);
        assert.deepEqual(svg.badNodes,[]);
        assert.ok(svg.title && svg.description);
        assert.match(svg.layout,/LAYOUT viewport=/);
        assert.equal(svg.width,width);
        const floor=variant==='svg_mobile'?17:17;
        for (const t of svg.text) {
          assert.ok(t.x>=0 && t.y>=0 && t.x+t.width<=svg.width && t.y+t.height<=svg.height, JSON.stringify({issue:'overflow',...t}));
          assert.ok(t.size>=floor);
          assert.ok(t.contrast>=4.5, 'contrast '+t.contrast+' '+t.text);
          assert.ok(svg.layout.includes(t.text.replace(/"/g,"'")), 'every text run has layout coordinates: '+t.text);
        }
        for(let a=0;a<svg.text.length;a++) for(let b=a+1;b<svg.text.length;b++) {
          const x=svg.text[a],y=svg.text[b];
          const overlap=Math.min(x.x+x.width,y.x+y.width)-Math.max(x.x,y.x)>0 && Math.min(x.y+x.height,y.y+y.height)-Math.max(x.y,y.y)>0;
          assert.equal(overlap,false,'text overlap: '+x.text+' / '+y.text);
        }
      });
    }
    geometry.push({variant,report});
    if(output) {
      // Keep screenshots at the actual content height; some headless drivers
      // repeat raster tiles when a much taller blank viewport is captured.
      const height=await page.evaluate(()=>Math.ceil(document.querySelector('figure:last-child').getBoundingClientRect().bottom)+16);
      await page.setViewport({width:width+32,height,deviceScaleFactor:1});
      await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
      await page.screenshot({path:path.join(output,variant==='svg'?'desktop.png':'mobile.png'),fullPage:false});
    }
  }
  check('drawings perform no network requests',()=>assert.deepEqual(requests,[]));
} finally {await browser.close();}
if(output) fs.writeFileSync(path.join(output,'validation.json'),JSON.stringify({checked_at:new Date().toISOString(),checks,scope:'Editorial source assertions and isolated SVG rendering; no Lean build or kernel replay.',geometry},null,2)+'\n');
console.log(`${checks} research-explainer checks passed`);

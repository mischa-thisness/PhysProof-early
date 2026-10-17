#!/usr/bin/env python3
"""Apply prepared patches only to newly created, private synthetic fixtures."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('prepare_patch', HERE / 'prepare_patch.py')
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
BASE = 'ce1efb6933d2651007709c1c940730cbaee7a796'
GEMINI = 'ed47ffd08add8e6815a91f16cc71a461511b3e49'
ROUTE_FILES = list(mod.FILES[:4])


def run(command, cwd, text=None):
    r = subprocess.run(command, cwd=cwd, input=text, text=True, capture_output=True)
    if r.returncode:
        raise RuntimeError(json.dumps({'command': command, 'exit':r.returncode,
            'stderr':r.stderr[-2500:], 'stdout':r.stdout[-1000:]}))
    return r.stdout


NODE_CHECK = r'''
import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
const dir=process.argv[2];
const {PAPERS_JS}=await import(pathToFileURL(dir+'/dashboard/src/html/papers.js'));
const {SITE_PAGES}=await import(pathToFileURL(dir+'/dashboard/src/lib/site-registry.js'));
const {PAPER_GUIDES}=await import(pathToFileURL(dir+'/dashboard/src/lib/reading-guide.js'));
new vm.Script(PAPERS_JS);
const old={href:'/synthetic-existing',label:'Keep existing data'};
const ctx={PP_PAPERS:[old],Promise:undefined};
vm.createContext(ctx); vm.runInContext(PAPERS_JS,ctx);
vm.runInContext('_ensureTheoPhysEvalGPT6Paper();_ensureTheoPhysEvalGPT6Paper();',ctx);
assert.equal(ctx.PP_PAPERS.filter(x=>x.href==='/theophyseval-gpt6').length,1);
assert.match(ctx.PP_PAPERS.find(x=>x.href==='/theophyseval-gpt6').label,/GPT-6-Astra/);
assert.equal(ctx.PP_PAPERS[0],old);
if (PAPERS_JS.includes('function _ensureTheoPhysEvalPaper()')) {
  vm.runInContext('_ensureTheoPhysEvalPaper();_ensureTheoPhysEvalGPT6Paper();_ensureTheoPhysEvalPaper();',ctx);
  assert.equal(ctx.PP_PAPERS.filter(x=>x.href==='/theophyseval-gemini-4-argon').length,1);
  assert.equal(ctx.PP_PAPERS.filter(x=>x.href==='/theophyseval-gpt6').length,1);
}
assert.equal(SITE_PAGES.filter(x=>x.href==='/theophyseval-gpt6').length,1);
assert.match(SITE_PAGES.find(x=>x.href==='/theophyseval-gpt6').label,/GPT-6-Astra/);
assert(PAPER_GUIDES['/theophyseval-gpt6'].limit.includes('official benchmark score'));
const source=fs.readFileSync(dir+'/dashboard/src/index.js','utf8');
const start=source.indexOf('      // Source-bound reading edition');
const end=source.indexOf('      if (path === "/stochastic-superoptimization"',start);
const routes=source.slice(start,end);
const tex='\\documentclass{article}\nSYNTHETIC ONLY\n';
const context={Response,THEOPHYSEVAL_GPT6_HTML:'<h1>Synthetic paper</h1>',THEOPHYSEVAL_GPT6_TEX:tex,
  THEOPHYSEVAL_GPT6_AUDIT:{scope:'synthetic'},THEOPHYSEVAL_GPT6_SOURCES:{references:[{id:'synthetic-1'}]},
  THEOPHYSEVAL_GPT6_WEB_RECEIPT:{schema_version:1,html_sha256:'synthetic-hash'},withChrome:x=>x,withLeanRefs:x=>x,
  withSecurityHeaders:x=>({...x,'X-Content-Type-Options':'nosniff'})};
vm.createContext(context);
vm.runInContext('function fetchPath(path) {'+routes+'return new Response("not found",{status:404});}',context);
for (const path of ['/theophyseval-gpt6','/theophyseval-gpt6/']) {
  const r=context.fetchPath(path); assert.equal(r.status,200); assert.match(r.headers.get('Content-Type'),/^text\/html/);
}
const download=context.fetchPath('/theophyseval-gpt6/main.tex');
assert.equal(await download.text(),tex);
assert.match(download.headers.get('Content-Disposition'),/^attachment;/);
assert.equal(download.headers.get('X-Content-Type-Options'),'nosniff');
assert.deepEqual(await context.fetchPath('/theophyseval-gpt6/publication-audit.json').json(),{scope:'synthetic'});
assert.deepEqual(await context.fetchPath('/theophyseval-gpt6/source-audit.json').json(),{references:[{id:'synthetic-1'}]});
const webReceipt=context.fetchPath('/theophyseval-gpt6/web-receipt.json');
assert.equal(webReceipt.status,200);
assert.equal(webReceipt.headers.get('Content-Type'),'application/json; charset=utf-8');
assert.equal(webReceipt.headers.get('Content-Disposition'),'attachment; filename="theophyseval-gpt6-web-receipt.json"');
assert.equal(webReceipt.headers.get('X-Content-Type-Options'),'nosniff');
assert.equal(webReceipt.headers.get('Cache-Control'),'public, max-age=300');
assert.deepEqual(await webReceipt.json(),{schema_version:1,html_sha256:'synthetic-hash'});
for (const path of ['/theophyseval-gpt6/paper.pdf','/theophyseval-gpt6/main.pdf','/theophyseval-gpt6/missing'])
  assert.equal(context.fetchPath(path).status,404);
console.log(JSON.stringify({emitted_script_syntax:true,card_idempotent:true,existing_card_preserved:true,
  gemini_helper_preserved:PAPERS_JS.includes('function _ensureTheoPhysEvalPaper()'),
  synthetic_routes:true,tex_exact:true,audit_semantic:true,source_audit_semantic:true,
  web_receipt_semantic_and_headers:true,card_and_registry_model_gpt6_astra:true,no_pdf_route:true}));
'''


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repository',type=Path,required=True)
    p.add_argument('--caller-checkout',type=Path,required=True)
    p.add_argument('--private-parent',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    args=p.parse_args()
    parent=Path(tempfile.mkdtemp(prefix='publication-fixtures-',dir=args.private_parent))
    sources=list(mod.FILES)+['dashboard/src/data/glossary-entries.json']
    before={name:hashlib.sha256((args.caller_checkout/name).read_bytes()).hexdigest() for name in sources}
    cases=[]
    for label in ['caller-checkout','main','main-plus-gemini-routing']:
        fixture=parent/label
        fixture.mkdir()
        for name in sources:
            data=(args.caller_checkout/name).read_text() if label=='caller-checkout' else run(['git','show',BASE+':'+name],args.repository)
            dest=fixture/name;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_text(data)
        (fixture/'package.json').write_text('{"type":"module"}\n')
        if label=='main-plus-gemini-routing':
            delta=run(['git','diff',GEMINI+'^',GEMINI,'--',*ROUTE_FILES],args.repository)
            run(['git','apply','--check','-'],fixture,delta)
            run(['git','apply','-'],fixture,delta)
        original={name:(fixture/name).read_text() for name in mod.FILES}
        patch,receipt=mod.prepare(fixture)
        run(['git','apply','--check','-'],fixture,patch)
        run(['git','apply','-'],fixture,patch)
        for name in mod.FILES:
            content=(fixture/name).read_text()
            assert hashlib.sha256(content.encode()).hexdigest()==receipt['output_sha256'][name]
            if name.endswith(('.js','.mjs')):
                run(['node','--input-type=module','--check'],fixture,content)
        # Every original line survives in order. The patch only inserts content.
        for name in mod.FILES:
            lines=iter((fixture/name).read_text().splitlines())
            for old in original[name].splitlines():
                if name=='dashboard/esbuild.config.mjs' and "loader: {" in old:
                    old=old.replace("'.bib': 'text'", "'.bib': 'text', '.tex': 'text'")
                assert any(line==old for line in lines),(name,old)
        probe=fixture/'probe.mjs';probe.write_text(NODE_CHECK)
        behavior=json.loads(run(['node',str(probe),str(fixture)],fixture))
        try: mod.prepare(fixture)
        except ValueError: repeated=True
        else: raise AssertionError('Already registered checkout was not rejected')
        # Real narrow precondition failures, never patched by guessing.
        ids=[r['id'] for r in json.loads((fixture/'dashboard/src/data/glossary-entries.json').read_text())]
        rejected=[]
        for kind in ['missing-route-anchor','missing-glossary-id','partial-existing-registration']:
            broken=dict(original); altered_ids=ids
            if kind=='missing-route-anchor': broken[mod.FILES[0]]=broken[mod.FILES[0]].replace('      if (path === "/stochastic-superoptimization"','      if (path === "/different"')
            if kind=='missing-glossary-id': altered_ids=[i for i in ids if i!='lean4']
            if kind=='partial-existing-registration': broken[mod.FILES[6]]+='\n/theophyseval-gpt6\n'
            try: mod.transform(broken,altered_ids)
            except ValueError: rejected.append(kind)
            else: raise AssertionError(kind+' was not rejected')
        cases.append({'fixture':label,'source':str(args.caller_checkout) if label=='caller-checkout' else BASE,
            'overlay_commit':GEMINI if label=='main-plus-gemini-routing' else None,
            'patch_sha256':receipt['patch_sha256'],'input_sha256':receipt['input_sha256'],
            'output_sha256':receipt['output_sha256'],'patch_application':True,'source_preserved':True,
            'javascript_syntax':True,'behavior':behavior,'repeat_registration_rejected':repeated,
            'negative_controls_rejected':rejected})
    after={name:hashlib.sha256((args.caller_checkout/name).read_bytes()).hexdigest() for name in sources}
    assert before==after,'Caller source changed during validation; inspect concurrent edits before accepting receipt'
    result={'schema_version':1,'status':'PASS','fixture_parent':str(parent),'cases':cases,
        'test_source_sha256':{name:hashlib.sha256((HERE/name).read_bytes()).hexdigest() for name in ['prepare_patch.py','validate_patch.py']},
        'caller_unchanged_during_test':True,'official_feedback_read':False,'other_model_scope':'Four routing-interface source files only; no papers, graders, solutions or jobs.',
        'limits':['Synthetic route tests stub chrome/Lean-link transforms; full Worker build and browser smoke remain integrator gates.',
                  'No Lean, full glossary gate, manuscript rendering, deployment, or live verification performed.',
                  'The separate submitted glossary-coverage claim must be resolved by the named integrator.']}
    args.output.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({'status':'PASS','cases':len(cases),'negative_controls':sum(len(c['negative_controls_rejected']) for c in cases),'output':str(args.output)}))


if __name__=='__main__': main()

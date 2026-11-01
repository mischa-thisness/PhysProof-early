from pathlib import Path
import subprocess,json,hashlib,datetime,time,sys
root=Path.cwd();out=root/'META/honesty-evidence-2026-10-31/six-lens-followup/lane-a'
owned=['scripts/_honesty_binding.py','scripts/axiom-closure-census.py','scripts/classify-proof-kind.py','scripts/genuine-closure-check.py','tests/test-honesty-evidence.py','tests/test-axiom-census-cache.py','tests/test-census-contract-root-module.py']
commands=[('final-honesty',['python3','tests/test-honesty-evidence.py']),('final-cache',['python3','tests/test-axiom-census-cache.py']),('final-root-module',['python3','tests/test-census-contract-root-module.py']),('final-syntax',['python3','-c','import ast,pathlib,sys; [ast.parse(pathlib.Path(p).read_text(),filename=p) for p in sys.argv[1:]]',*owned]),('final-whitespace',['git','diff','--check','--',*owned]),('final-mutations',['python3',str(out/'mutation-controls.py')]),('final-corpus',['python3',str(out/'real-corpus-reproduction.py')])]
rows=[]
for name,argv in commands:
 before=time.monotonic();r=subprocess.run(argv,cwd=root,capture_output=True,text=True,timeout=120)
 log=out/(name+'.log');log.write_text(r.stdout+r.stderr)
 rows.append({'name':name,'command':argv,'cwd':str(root),'exit_code':r.returncode,'elapsed_seconds':round(time.monotonic()-before,3),'log':str(log.relative_to(root)),'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest()})
receipt={'schema_version':1,'task':'honesty-evidence-2026-10-31','lane':'A','author':'Codex','base_commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(),'recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'source_sha256':{p:hashlib.sha256((root/p).read_bytes()).hexdigest() for p in owned},'commands':rows,'passed':all(x['exit_code']==0 for x in rows),'scope':'Python fixtures and retained-corpus controls only. No Lean build, fresh census query, source-replay certificate, canonical stores, registry, or main mutation.'}
p=out/'validation-receipt.json';p.write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps({'passed':receipt['passed'],'receipt':str(p),'receipt_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'commands':[(x['name'],x['exit_code']) for x in rows],'source_sha256':receipt['source_sha256']},indent=2))
sys.exit(0 if receipt['passed'] else 1)

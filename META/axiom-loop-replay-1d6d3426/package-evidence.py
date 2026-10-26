from pathlib import Path
import json,hashlib,subprocess,gzip,re,datetime,shutil
r=Path.cwd();a=Path(__file__).parent;task='axiom-loop-replay-1d6d3426';m=r/'META'/task;m.mkdir(exist_ok=False);h=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest();digest=lambda b:hashlib.sha256(b).hexdigest();save=lambda p,d:p.write_text(json.dumps(d,indent=2)+'\n');base='1d6d342646a9b8c829c40eb39190b1b4d040ea76';assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==base
b=json.loads((a/'baseline.json').read_text());assert all(h(r/p)==x for p,x in b.items());proc=subprocess.Popen(['git','cat-file','--batch'],stdin=subprocess.PIPE,stdout=subprocess.PIPE)
for p,x in b.items():
 proc.stdin.write((base+':'+p+'\n').encode());proc.stdin.flush();hdr=proc.stdout.readline().decode().split();assert hdr[1]=='blob';data=proc.stdout.read(int(hdr[2]));assert proc.stdout.read(1)==b'\n';assert digest(data)==x,p
proc.stdin.close();assert proc.wait()==0
start=json.loads((a/'replay-start.json').read_text());result=json.loads((a/'replay-result.json').read_text());build=json.loads((a/'full-build-02.json').read_text());assert result['exit_code']==0 and result['source_unchanged'] and 'CLEAN (1059 modules verified)' in result['result_text'];assert result['fingerprint_before']==result['fingerprint_after']==start['fingerprint'];assert h(a/'replay.log')==result['log_sha256'];assert h(a/'full-build-02.log')==build['log_sha256'] and build['exit_code']==0;assert h(a/'replay-start.json')==result['start_receipt_sha256'];assert h(a/'full-build-02.json')==start['full_build_receipt_sha256'];assert (r/'.envcheck-result').read_text()==result['result_text']
checker=r/'.lake/lean4checker';assert subprocess.check_output(['git','-C',str(checker),'rev-parse','HEAD'],text=True).strip()==start['checker_revision'];assert h(checker/'.lake/build/bin/lean4checker')==start['checker_binary_sha256'];assert h(r/'.lake/build/lib/lean/PhysProof.olean')==start['root_olean_sha256']
expected={p[:-5].replace('/','.') for p in b if p.startswith('PhysProof/') and p.endswith('.lean')}|{'PhysProof'};done=set();todo=['PhysProof']
while todo:
 n=todo.pop()
 if n in done:continue
 done.add(n)
 for line in re.findall(r'^import\s+([^\n]+)',Path(n.replace('.','/')+'.lean').read_text(),re.M):
  for child in line.split():
   if child=='PhysProof' or child.startswith('PhysProof.'):todo.append(child)
assert done==expected and len(expected)==1059
actual={str(p.relative_to(r/'.lake/build/lib/lean'))[:-6].replace('/','.') for p in (r/'.lake/build/lib/lean/PhysProof').rglob('*.olean')}|{'PhysProof'};assert actual==expected
packages=[]
for p in json.loads(Path('lake-manifest.json').read_text())['packages']:
 path=Path('.lake/packages')/p['name'];head=subprocess.check_output(['git','-C',str(path),'rev-parse','HEAD'],text=True).strip();dirty=subprocess.check_output(['git','-C',str(path),'status','--porcelain','--untracked-files=no'],text=True);assert head==p['rev'] and not dirty;packages.append({'name':p['name'],'rev':head,'tracked_status':dirty})
retained=[]
for name in ['baseline.json','setup.json','full-build.log','full-build.json','full-build-02.log','full-build-02.json','replay-start.json','replay.log','replay-result.json']:
 p=a/name;dest=m/(name+'.gz');raw=p.read_bytes();dest.write_bytes(gzip.compress(raw,mtime=0));assert gzip.decompress(dest.read_bytes())==raw;retained.append({'path':dest.name,'sha256':h(dest),'original_sha256':h(p),'original_bytes':len(raw),'roundtrip_exact':True})
for p,n in [(a.parent/'replay-integrated1058.py','runner-first.py'),(a.parent/'replay-integrated1058-attempt02.py','runner-final.py'),(a/'package.py','package-evidence.py')]:shutil.copyfile(p,m/n)
shutil.copyfile(r/'.envcheck-result',m/'envcheck-result.txt');save(m/'retention.json',retained);save(m/'modules.json',{'direct_root_imports':len(re.findall(r'^import ',Path('PhysProof.lean').read_text(),re.M)),'source_dependency_closure_and_olean_namespace_agree':True,'modules':sorted(expected)});save(m/'preservation.json',{'base':base,'current_and_exact_git_blobs_verified':len(b),'lean_files':sum(p.endswith('.lean') for p in b),'configs_and_wrappers':[{'path':p,'sha256':x} for p,x in b.items() if not p.endswith('.lean')],'baseline_gzip':'baseline.json.gz','baseline_gzip_sha256':h(m/'baseline.json.gz'),'baseline_uncompressed_sha256':h(a/'baseline.json'),'packages':packages,'checker_git_tracked_status':subprocess.check_output(['git','-C',str(checker),'status','--porcelain','--untracked-files=no'],text=True),'checker_main_sha256':h(checker/'Main.lean')})
(m/'report.md').write_text('''# Source-bound replay of integrated snapshot 1d6d3426

The unchanged full-build wrapper passes, then a forced isolated lean4checker replay reports CLEAN with all1059 PhysProof modules accepted:1058 source leaves and the root. The exact source commit is1d6d342646a9b8c829c40eb39190b1b4d040ea76. Its root transitive project import closure, tracked project source inventory and compiled project module inventory agree exactly. All2660 prior Lean/config/wrapper files match current bytes and exact commit blobs. All ten package revisions remain clean and pinned.

The replay ran2746.745 seconds with two workers on CPUs14–15 and a3600-second timeout. Project compiled-artifact content and dependency-artifact metadata fingerprint f86358986af2e2f51a7b39a25cb89fca61cfc9fc6145749c94ba0aaed73a2821 matches before and after. The private cache is a distinct-inode reflink of the exact integrated-source build; the preceding full wrapper took7.014 seconds. This is fresh execution of the external checker over an incremental full build, not an independent clean-cache bootstrap.

The pinned checker uses its default replayFromImports mode: each project module is checked against imported dependencies. This is not --fresh replay of the entire transitive dependency environment, a second independent kernel implementation, or an axiom-free certificate. Declared project axioms remain declared assumptions. The unchanged envcheck wrapper retains its verdict, not the complete per-module checker stdout. The full wrapper output, verdict output, fingerprints, checker source/binary identity and execution receipts are retained.

The first setup selected nonexistent CPUs24–25 on this0–23 host; taskset failed before entering the wrapper. That failed log/receipt and original setup remain verbatim alongside the corrected second attempt. No Lean source, wrapper, checker, guard or package was changed. This unassigned investigation used LAKE_NO_EMIT=1 and did not run canonical lifecycle.

The newer worker branches after this integrated snapshot are outside this replay. Integration, named-export assumption checks, public deployment and public readback remain separate.
''')
validation={'at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'task':task,'base_commit':base,'session':None,'source_and_artifact_inventory_modules':1059,'project_leaves':1058,'full_build':build,'replay':result,'checker_revision':start['checker_revision'],'checker_binary_sha256':start['checker_binary_sha256'],'root_olean_sha256':start['root_olean_sha256'],'baseline_count':len(b),'baseline_original_sha256':h(a/'baseline.json'),'environment':{'LAKE_NO_EMIT':'1','PHYSPROOF_SESSION_ID':'unset','ENVCHECK_TIMEOUT':'3600','ENVCHECK_WORKERS':'2','LEAN_NUM_THREADS':'2'},'cpu_affinity':[14,15],'evidence':[{'path':p.name,'sha256':h(p)} for p in sorted(m.iterdir()) if p.is_file()],'grade':'Fresh isolated default replayFromImports kernel verification of all1059 project modules; incremental cache, declared axioms retained, no new worker leaf, clean-cache bootstrap, independent kernel implementation, integration or publication claim.'};save(m/'validation.json',validation);print(json.dumps({'validation_sha256':h(m/'validation.json'),'report_sha256':h(m/'report.md'),'modules':1059,'baseline':len(b),'retained':len(retained),'packages':len(packages),'result':'CLEAN'}),flush=True)

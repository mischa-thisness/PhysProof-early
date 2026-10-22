"""Independent read-only rehash of parent's frozen release; output only own META."""
from pathlib import Path
import hashlib,json,re,subprocess,datetime
R=Path('/home/mischa/.codex/worktrees/axiom-main-release/PhysProof')
M=R/'META/axiom-main-release-2026-10-22'
OUT=Path(__file__).resolve().parent
sha=lambda b:hashlib.sha256(b).hexdigest()
def filehash(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def git(*args):return subprocess.check_output(['git',*args],cwd=R)
def obj(rev,p):return git('show',rev+':'+p)
def read(p):return json.loads(p.read_text())
receipt=read(M/'full-build01-result.json'); before=read(M/'snapshot-before.json'); lineage=read(M/'build-lineage.json'); integ=read(M/'integration-review.json'); census=read(M/'axiom-census.json')
rev=receipt['revision']; prior=Path(before['predecessor_snapshot']); PM=prior.parent.parent
pr=read(PM/'full-build01-result.json'); pl=read(PM/'build-lineage.json')
errors=[]
def ck(ok,what):
 if not ok:errors.append(what)
ck(rev=='931956883e6690fcf5f09c96f440f769d3400a30','source revision')
paths=['PhysProof.lean',*[str(p.relative_to(R)) for p in (R/'PhysProof').rglob('*.lean')],'lean-toolchain','lakefile.toml','lake-manifest.json']
ck(set(paths)==set(receipt['inputs'])==set(before['inputs_before']),'input set')
for p,h in receipt['inputs'].items():
 ck(filehash(R/p)==h==sha(obj(rev,p))==before['inputs_before'][p]['sha256'],'source hash '+p)
 ck((R/p).stat().st_mtime_ns==before['inputs_before'][p]['mtime_ns'],'source mtime '+p)
print('inputs checked',len(paths),flush=True)
arts=lineage['project_artifacts_after']
for p,v in arts.items():
 f=R/p;ck(f.exists(),'artifact missing '+p)
 if f.exists():
  ck(filehash(f)==v['sha256'] and f.stat().st_mtime_ns==v['mtime_ns'] and f.stat().st_size==v['bytes'],'artifact '+p)
print('artifacts checked',len(arts),flush=True)
fresh=0
for p in paths:
 if not p.endswith('.lean'):continue
 a=R/'.lake/build/lib/lean'/Path(p).with_suffix('.ilean')
 ck(a.exists(),'ilean missing '+p)
 if a.exists():ck(a.stat().st_mtime_ns>=(R/p).stat().st_mtime_ns,'ilean stale '+p);fresh+=1
preserved=[]
for p,h in pr['inputs'].items():
 ck(filehash(prior/p)==h,'predecessor source '+p)
 if receipt['inputs'].get(p)==h:
  ck((prior/p).stat().st_mtime_ns==(R/p).stat().st_mtime_ns,'preserved mtime '+p);preserved.append(p)
ck(len(preserved)==before['unchanged_inputs_preserved_count'],'preserved count')
pa=pl['project_artifacts_after']; exact=changed=new=0
for p,v in arts.items():
 if p in pa:
  ck(filehash(prior/p)==pa[p]['sha256'],'predecessor artifact '+p)
  if v==pa[p]:exact+=1
  else:changed+=1
 else:new+=1
print('predecessor checked',len(preserved),exact,changed,new,flush=True)
dep_same=dep_changed=0
for f in (prior/'.lake/packages').rglob('*.trace'):
 rel=f.relative_to(prior); g=R/rel
 if g.exists() and filehash(g)==filehash(f) and g.stat().st_mtime_ns==f.stat().st_mtime_ns:dep_same+=1
 else:dep_changed+=1
log=M/'full-build01.log'; text=log.read_text()
ck(filehash(log)==receipt['log_sha256'],'full log hash')
ck(receipt['exit_code']==0 and (M/'full-build01.log.exit').read_text().strip()=='0','exit code')
ck((M/'full-build01.log.target').read_text().strip()=='','full target')
ck(re.findall(r'Build completed successfully \((\d+) jobs\)\.',text)[-1:] == ['9202'],'jobs')
ck(filehash(PM/'full-build01.log')==pr['log_sha256']==before['predecessor_log_sha256'],'predecessor log hash')
for p,h in integ['reviewed_lean_files_identical_to_batch'].items():
 ck(sha(obj(rev,p))==sha(obj(integ['accepted_batch'],p))==h,'batch preservation '+p)
for p,h in integ['validation_files_identical_to_main'].items():
 ck(sha(obj(rev,p))==sha(obj(integ['current_main_base'],p))==h,'validation preservation '+p)
# Independent comment/string lexer; never execute imported scanner code.
def clean(t):
 out=[];i=0;depth=0;quote=False
 while i<len(t):
  if depth:
   if t.startswith('/-',i):depth+=1;i+=2
   elif t.startswith('-/',i):depth-=1;i+=2
   else:out.append('\n' if t[i]=='\n' else ' ');i+=1
  elif quote:
   if t[i]=='\\':out.extend('  ');i+=2
   elif t[i]=='"':quote=False;out.append(' ');i+=1
   else:out.append('\n' if t[i]=='\n' else ' ');i+=1
  elif t.startswith('/-',i):depth=1;out.extend('  ');i+=2
  elif t.startswith('--',i):
   j=t.find('\n',i)
   if j<0:break
   out.append('\n');i=j+1
  elif t[i]=='"':quote=True;out.append(' ');i+=1
  else:out.append(t[i]);i+=1
 return ''.join(out)
def ax(rev):
 out=set()
 files=git('ls-tree','-r','--name-only',rev,'PhysProof').decode().splitlines()
 for p in files:
  if p.endswith('.lean'):
   for m in re.finditer(r'^\s*(?:(?:private|protected|noncomputable)\s+)*axiom\s+([^\s:(]+)',clean(obj(rev,p).decode()),re.M):out.add((p,m.group(1)))
 return out
old= ax(integ['current_main_base']); cur=ax(rev)
ck(len(old)==124 and len(cur)==112 and len(old-cur)==12 and not cur-old,'independent axiom census')
ck({(v['file'],v['name']) for v in census['removed']}==old-cur,'removed set matches')
ck(not (R/'.lake').is_symlink() and not (R/'.env').exists(),'private cache/env')
result=dict(reviewer='/root/axiom_triage_foundations',checked_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),source_commit=rev,passed=not errors,errors=errors,receipt_sha256=filehash(M/'full-build01-result.json'),full_log_sha256=filehash(log),lineage_sha256=filehash(M/'build-lineage.json'),snapshot_before_sha256=filehash(M/'snapshot-before.json'),inputs_rehashed=len(paths),source_hash_and_actual_mtime_changes=0 if not errors else 'see errors',artifacts_rehashed=len(arts),fresh_ileans=fresh,predecessor_source=pr['revision'],unchanged_source_metadata_preserved=len(preserved),artifacts_identical_to_predecessor=exact,artifacts_changed=changed,artifacts_new=new,dependency_traces_identical=dep_same,dependency_traces_changed=dep_changed,batch_lean_bytes_preserved=len(integ['reviewed_lean_files_identical_to_batch']),main_validation_bytes_preserved=len(integ['validation_files_identical_to_main']),census=dict(before=len(old),after=len(cur),removed=[{'file':p,'name':n} for p,n in sorted(old-cur)],added=[{'file':p,'name':n} for p,n in sorted(cur-old)]),full_jobs=9202,observed_built_modules=len(re.findall(r'\[\d+/\d+\] Built ([^\n]+)',text)),scope='Read-only independent source/artifact/actual-metadata audit of existing local incremental full-wrapper evidence. No duplicate build, independent clean kernel replay, deployment or public readback claimed.')
(OUT/'release-independent-review.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))

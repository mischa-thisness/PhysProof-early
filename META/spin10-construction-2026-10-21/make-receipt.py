from pathlib import Path
import datetime,gzip,hashlib,json,re,subprocess
ROOT=Path(__file__).resolve().parents[2]
BASE='85c4d81a79765e098c7f06a4ebec0b32e4982553'
SOURCE='0fb2e9f045cafd8f376ead4d08163b053c5218d9'
META=Path(__file__).resolve().parent
paths=['PhysProof/Algebra/LieGroup/EuclideanSpin.lean','PhysProof/Physics/GUT/Spin10Model.lean']
def git(*args):return subprocess.check_output(['git',*args],cwd=ROOT)
def sha(b):return hashlib.sha256(b).hexdigest()
def clean(s):
 out=[];i=0;depth=0
 while i<len(s):
  if depth:
   if s.startswith('/-',i):depth+=1;i+=2
   elif s.startswith('-/',i):depth-=1;i+=2
   else:i+=1
  elif s.startswith('/-',i):depth=1;i+=2
  elif s.startswith('--',i):
   k=s.find('\n',i);i=len(s) if k<0 else k
  else:out.append(s[i]);i+=1
 return ' '.join(''.join(out).split())
source={}
for p in paths:
 data=(ROOT/p).read_bytes();assert data==git('show',SOURCE+':'+p)
 source[p]={'sha256':sha(data),'git_blob':git('rev-parse',SOURCE+':'+p).decode().strip()}
b=git('show',BASE+':'+paths[1]).decode();s=(ROOT/paths[1]).read_text();marker='axiom Spin10.instCompactSimpleLieGroup'
assert clean(b[b.index(marker):])==clean(s[s.index(marker):])
pat=r'(?m)^(?:private\s+)?axiom\s+([\w.]+)\s*([^\n]*(?:\n[ \t]+[^\n]+)*)'
bd={m[0]:' '.join(m[1].split()) for m in re.findall(pat,b)};sd={m[0]:' '.join(m[1].split()) for m in re.findall(pat,s)}
sig={'baseline':BASE,'source':SOURCE,'removed_axioms':sorted(set(bd)-set(sd)),'added_axioms':sorted(set(sd)-set(bd)),'remaining_signatures_equal':{n:sd[n]==bd[n] for n in sd},'executable_tail_from_compact_simple_axiom_unchanged':True,'data_declarations_keep_original_types':{'Spin10':'Type','Spin10.instGroup':'Group Spin10','Spin10.instTopologicalSpace':'TopologicalSpace Spin10'}}
(META/'signature-audit.json').write_text(json.dumps(sig,indent=2)+'\n')
logs=[];(META/'build-logs').mkdir(exist_ok=True)
for p in sorted(META.glob('build[0-9][0-9].log')):
 raw=p.read_bytes(); archive=META/'build-logs'/(p.name+'.gz');archive.write_bytes(gzip.compress(raw,mtime=0))
 logs.append({'name':p.name,'sha256':sha(raw),'archive':str(archive.relative_to(META)),'archive_sha256':sha(archive.read_bytes()),'exit':int(Path(str(p)+'.exit').read_text()),'target':Path(str(p)+'.target').read_text(),'success_line':[x for x in raw.decode().splitlines() if x.startswith('Build completed successfully')]})
inputs={}
for p in git('ls-files','*.lean','lean-toolchain','lake-manifest.json').decode().splitlines():
 data=(ROOT/p).read_bytes()
 if p.startswith('PhysProof/') or p in ['PhysProof.lean','lakefile.lean','lean-toolchain','lake-manifest.json']:
  assert data==git('show',SOURCE+':'+p)
  inputs[p]=sha(data)
(META/'input-hashes.json').write_text(json.dumps(inputs,indent=2,sort_keys=True)+'\n')
receipt={'source':SOURCE,'base':BASE,'created_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'toolchain':(ROOT/'lean-toolchain').read_text().strip(),'source_files':source,'input_count':len(inputs),'input_manifest_sha256':sha((META/'input-hashes.json').read_bytes()),'selected_build':'build07.log','builds':logs,'pure_kernel_guards':[line.strip().split(' ',1)[1] for p in paths for line in (ROOT/p).read_text().splitlines() if line.startswith('assert_pure_kernel ')],'scope':'Local targeted wrapper build with inherited dependency cache; not full integration or independent clean kernel replay','source_signature_status':git('log','-1','--format=%G?',SOURCE).decode().strip()}
(META/'build-receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
# Exact source snapshots for reproducible bounded scanner comparisons.
for mode in ['candidate','baseline']:
 for p in paths:
  dest=META/'scan-source'/mode/p;dest.parent.mkdir(parents=True,exist_ok=True)
  if mode=='candidate':dest.write_bytes((ROOT/p).read_bytes())
  else:
   r=subprocess.run(['git','show',BASE+':'+p],cwd=ROOT,capture_output=True)
   if r.returncode==0:dest.write_bytes(r.stdout)
scans=[]
for script in ['detect-conditional-form.py','detect-axiom-discharge.py','detect-exfalso-vacuous.py','detect-degenerate-witness.py']:
 for mode in ['candidate','baseline']:
  out=META/(mode+'-'+script.removesuffix('.py')+'.json')
  r=subprocess.run(['python3','scripts/'+script,'--root',str((META/'scan-source'/mode).relative_to(ROOT)),'--json'],cwd=ROOT,capture_output=True,text=True)
  out.write_text(r.stdout);(META/(out.stem+'.stderr')).write_text(r.stderr)
  scans.append({'script':script,'mode':mode,'exit':r.returncode,'output':out.name,'sha256':sha(r.stdout.encode())})
(META/'scan-receipt.json').write_text(json.dumps({'runs':scans,'note':'Standalone exact-source corpus scans; no canonical reports or project-wide registry coverage. Existing baez_huerta_commutative discharge remains in both baseline and candidate.'},indent=2)+'\n')
print(json.dumps({'source':SOURCE,'inputs':len(inputs),'signature':receipt['source_signature_status'],'guards':len(receipt['pure_kernel_guards']),'build07':logs[-1]['success_line'],'removed':sig['removed_axioms']},indent=2))

#!/usr/bin/env python3
"""Run one local validation, retaining exact logs and restoring only claimed generated outputs."""
from pathlib import Path
import subprocess,sys,json,hashlib,gzip,os,stat,datetime
ROOT=Path(__file__).resolve().parents[2]; META=Path(__file__).resolve().parent
AUX=['META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md','Papers/heritable-whole/index.html','Papers/heritable-whole/plain-language.md','Papers/materials-technology/claim-audit.json','Papers/materials-technology/index.html','Papers/materials-technology/paper.md','dashboard/src/atlas/data/gloss.gen.js','dashboard/src/data/openai-math.json','dashboard/src/data/unified-validation.json','dashboard/src/html/astra-nature-text.js','dashboard/src/lib/surface-receipt.js']
GENERATED=['dashboard/src/html/glossary.js','dashboard/src/lib/glossary-index.js','docs/generated/dashboard-glossary.md']
def sha(b):return hashlib.sha256(b).hexdigest()
def git(*args):return subprocess.check_output(['git',*args],cwd=ROOT)
def inventory():return {p:sha((ROOT/p).read_bytes()) for p in git('ls-files','-z').decode().split('\0') if p and (ROOT/p).is_file()}
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
name=sys.argv[1];cmd=sys.argv[2:];assert name.replace('-','').isalnum() and cmd
out=META/'checks'/name;out.mkdir(parents=True,exist_ok=False)
for claim in ['stable-living-proof-claim.json','stable-living-proof-outputs-claim.json']:
 c=json.loads((Path('/home/mischa/projects/PhysProof/.git/loop-start-receipts/20261012T060018Z')/claim).read_text())
 assert c['worktree']==str(ROOT)
 r=subprocess.run(['python3','scripts/coordination.py','check','--task',c['task'],'--token',c['token']],cwd=ROOT,capture_output=True)
 assert r.returncode==0, r.stderr.decode()
before=inventory();index=git('ls-files','-s','-z');snap={p:(ROOT/p).read_bytes() for p in AUX};modes={p:stat.S_IMODE((ROOT/p).stat().st_mode) for p in AUX}
(out/'tracked-before.json').write_text(json.dumps(before,indent=2)+'\n')
for i,p in enumerate(AUX):(out/f'aux-{i}.before.gz').write_bytes(gzip.compress(snap[p],mtime=0))
e=os.environ.copy();e.update(PHYSPROOF_AGENT='Codex stable Living Proof glossary worker',PHYSPROOF_SESSION_ID='953',PHYSPROOF_INVESTIGATION_ID='glossary-stable-living-proof-2026-10-12',LAKE_NO_EMIT='1');e.pop('SESSION_ID',None)
start=now()
with (out/'command.log').open('wb') as f:r=subprocess.run(cmd,cwd=ROOT,env=e,stdout=f,stderr=subprocess.STDOUT)
log=(out/'command.log').read_bytes();(out/'command.log.gz').write_bytes(gzip.compress(log,mtime=0))
after=inventory();unexpected=[p for p in before if before[p]!=after.get(p) and p not in AUX+GENERATED]
rec={'command':cmd,'cwd':str(ROOT),'session_id':953,'start':start,'finish':now(),'exit_code':r.returncode,'head_before_or_after':git('rev-parse','HEAD').decode().strip(),'log_sha256':sha(log),'log_gzip_sha256':sha((out/'command.log.gz').read_bytes()),'unexpected_tracked_changes':unexpected,'index_unchanged':index==git('ls-files','-s','-z'),'restored':False,'auxiliary':[]}
(out/'receipt.json').write_text(json.dumps(rec,indent=2)+'\n')
assert not unexpected and rec['index_unchanged'], 'Refusing restoration: source or index changed unexpectedly'
for i,p in enumerate(AUX):
 current=(ROOT/p).read_bytes();(out/f'aux-{i}.after.gz').write_bytes(gzip.compress(current,mtime=0))
 assert sha(current)==after[p]
 (ROOT/p).write_bytes(snap[p]);os.chmod(ROOT/p,modes[p])
 rec['auxiliary'].append({'path':p,'mode':modes[p],'before_sha256':sha(snap[p]),'after_sha256':sha(current),'restored_sha256':sha((ROOT/p).read_bytes())})
rec['restored']=True
(out/'receipt.json').write_text(json.dumps(rec,indent=2)+'\n')
print(json.dumps({'check':name,'exit_code':r.returncode,'restored':True,'unexpected':unexpected,'log_sha256':sha(log)}))
raise SystemExit(r.returncode)

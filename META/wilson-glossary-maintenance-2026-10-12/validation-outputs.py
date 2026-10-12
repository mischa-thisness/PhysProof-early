"""Snapshot and compare exactly authorized private build outputs; never broad-reset."""
import sys, json, hashlib, gzip, subprocess, datetime
from pathlib import Path
root=Path(__file__).resolve().parents[2]; meta=Path(__file__).resolve().parent
paths=['Papers/heritable-whole/index.html','Papers/heritable-whole/plain-language.md','Papers/materials-technology/index.html','Papers/materials-technology/claim-audit.json','Papers/materials-technology/paper.md','dashboard/src/html/astra-nature-text.js','dashboard/src/lib/surface-receipt.js','dashboard/src/data/openai-math.json','dashboard/src/data/unified-validation.json','META/openai-math-review-2026-10-06/INTEGRATION-LEDGER.md','dashboard/src/atlas/data/gloss.gen.js']
def h(b):return hashlib.sha256(b).hexdigest()
def manifest():
 return {p:h((root/p).read_bytes()) if (root/p).is_file() else None for p in subprocess.check_output(['git','ls-files','-z'],cwd=root).decode().split('\0') if p}
def save(p,b):p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(gzip.compress(b,mtime=0))
mode,label=sys.argv[1:];assert '/' not in label
out=meta/'validation-outputs'/label
if mode=='before':
 out.mkdir(parents=True,exist_ok=False)
 items=[]
 for i,p in enumerate(paths):
  f=root/p;b=f.read_bytes() if f.is_file() else None
  if b is not None:save(out/f'{i:02d}.before.gz',b)
  items.append({'path':p,'exists':b is not None,'sha256':h(b) if b is not None else None,'bytes':len(b) if b is not None else None})
 (out/'before.json').write_text(json.dumps({'at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'assigned_session':948,'items':items},indent=2)+'\n')
 save(out/'tracked-before.json.gz',json.dumps(manifest(),sort_keys=True).encode())
 print('Snapshotted exact 11 outputs and complete tracked-input hashes:',label)
elif mode=='after':
 before=json.loads((out/'before.json').read_text());tracked=json.loads(gzip.decompress((out/'tracked-before.json.gz').read_bytes()));now=manifest()
 changed=[p for p in tracked if now.get(p)!=tracked[p]];unexpected=sorted(set(changed)-set(paths))
 result={'at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'changed_tracked_paths':changed,'unexpected_tracked_changes':unexpected,'items':[]}
 for i,item in enumerate(before['items']):
  p=item['path'];f=root/p;b=f.read_bytes() if f.is_file() else None
  if b is not None:save(out/f'{i:02d}.after.gz',b)
  result['items'].append({'path':p,'exists':b is not None,'sha256':h(b) if b is not None else None,'bytes':len(b) if b is not None else None,'changed':(h(b) if b is not None else None)!=item['sha256']})
  if result['items'][-1]['changed']:
   diff=subprocess.run(['git','diff','--',p],cwd=root,capture_output=True,check=True).stdout
   save(out/f'{i:02d}.diff.gz',diff)
 (out/'after.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
 assert not unexpected,'Refusing restoration: unexpected tracked changes require owner review'
elif mode=='restore':
 before=json.loads((out/'before.json').read_text());after=json.loads((out/'after.json').read_text());assert not after['unexpected_tracked_changes']
 # Check every output first, then restore only this run's changed bytes.
 for item in after['items']:
  f=root/item['path'];current=h(f.read_bytes()) if f.is_file() else None
  assert current==item['sha256'],f'Concurrent change detected: {item["path"]}'
 restored=[]
 for i,(old,new) in enumerate(zip(before['items'],after['items'])):
  assert old['path']==new['path']
  if not new['changed']:continue
  f=root/old['path']
  if old['exists']:
   b=gzip.decompress((out/f'{i:02d}.before.gz').read_bytes());assert h(b)==old['sha256'];f.write_bytes(b)
  else:f.unlink()
  restored.append(old['path'])
 expected=json.loads(gzip.decompress((out/'tracked-before.json.gz').read_bytes()));current=manifest()
 assert all(current.get(p)==v for p,v in expected.items()),'Post-restoration tracked hashes differ'
 (out/'restoration.json').write_text(json.dumps({'restored':restored,'all_pre_run_tracked_hashes_restored':True,'concurrent_change_guard_passed':True},indent=2)+'\n')
 print('Verified restoration:',json.dumps(restored))
else:raise SystemExit('before | after | restore')

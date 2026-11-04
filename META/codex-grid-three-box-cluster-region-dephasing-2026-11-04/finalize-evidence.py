"""Revalidate complete owned package and exact gzip streams, then create its manifest."""
from pathlib import Path
import gzip, hashlib, json, re, subprocess
root=Path.cwd();task='codex-grid-three-box-cluster-region-dephasing-2026-11-04';meta=root/'META'/task
sha=lambda b:hashlib.sha256(b).hexdigest()
source=root/'PhysProof/Targets/GridThreeBoxClusterRegionDephasing.lean'
reading=json.loads((meta/'imports-and-reading.json').read_text())
for p in reading['manuals']+reading['dependencies']:assert sha((root/p['path']).read_bytes())==p['sha256'],p['path']
for p in json.loads((meta/'protected-inputs.json').read_text()):
 assert sha((root/p['path']).read_bytes())==p['sha256']
 assert (root/p['path']).read_bytes()==subprocess.check_output(['git','show','f1f9cded3722b3b630e12f61c526098ef4771133:'+p['path']],cwd=root)
assert source.read_bytes()==(meta/'source-attempt-3.target.lean.txt').read_bytes()
assert sha(source.read_bytes())=='f3d6c08aea8ce2be4f232fd8764e763ec979ec922f477e256a8520965dd745d9'
commit=json.loads((meta/'source-commit.json').read_text());assert commit['signature_status']=='G'
assert commit['owned_changed_paths']==[str(source.relative_to(root))]
for f in ['review-parent-final.json','review-maximal-final.json','review-loop-final.json']:
 assert (meta/f).exists()
storage=json.loads((meta/'storage.json').read_text());path=meta/'source-commit.log'
data=path.read_bytes() if path.exists() else gzip.decompress(Path(str(path)+'.gz').read_bytes())
zipped=gzip.compress(data,mtime=0);Path(str(path)+'.gz').write_bytes(zipped)
row={'original':path.name,'compressed':path.name+'.gz','raw_sha256':sha(data),'raw_bytes':len(data),
 'gzip_sha256':sha(zipped),'gzip_bytes':len(zipped),'roundtrip_exact':gzip.decompress(zipped)==data,
 'trailing_whitespace_lines_preserved':sum(bool(re.search(rb'[\t ]+$',l)) for l in data.splitlines())}
storage['lossless_artifacts']=[x for x in storage['lossless_artifacts'] if x['original']!=path.name]+[row]
for x in storage['lossless_artifacts']:
 blob=(meta/x['compressed']).read_bytes();original=gzip.decompress(blob)
 assert sha(blob)==x['gzip_sha256'] and sha(original)==x['raw_sha256'] and len(original)==x['raw_bytes']
 p=meta/x['original']
 if p.exists():assert p.read_bytes()==original;p.unlink()
storage['plain_raw_removal']='After final reviews, raw logs/diffs stored losslessly as gzip with exact hash/size/roundtrip and whitespace counts.'
(meta/'storage.json').write_text(json.dumps(storage,indent=2)+'\n')
manifest_path=meta/'artifact-manifest.json';files=[source]+sorted(p for p in meta.rglob('*') if p.is_file() and p!=manifest_path)
rows=[{'path':str(p.relative_to(root)),'sha256':sha(p.read_bytes()),'bytes':p.stat().st_size} for p in files]
manifest={'schema_version':1,'scope':'Owned Lean source and every owned META file, excluding only this manifest itself.',
 'source_commit':commit['commit'],'entry_count':len(rows),'entries':rows}
manifest_path.write_text(json.dumps(manifest,indent=2)+'\n')
for x in rows:
 b=(root/x['path']).read_bytes();assert sha(b)==x['sha256'] and len(b)==x['bytes']
assert len(rows)==len(list(meta.rglob('*')))
print(json.dumps({'manifest_sha256':sha(manifest_path.read_bytes()),'manifest_entries':len(rows),'owned_files':len(rows)+1,
 'gzip_roundtrips':len(storage['lossless_artifacts']),'source_commit':commit['commit']}))

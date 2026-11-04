"""Inventory every owned source/META artifact except the manifest itself."""
from pathlib import Path
import hashlib,json,subprocess
root=Path.cwd();meta=root/'META/codex-grid-three-box-cluster-region-channel-privacy-2026-11-04'
source=root/'PhysProof/Targets/GridThreeBoxClusterRegionChannelPrivacy.lean';out=meta/'artifact-manifest.json'
commit=json.loads((meta/'source-commit.json').read_text())['commit']
paths=[source]+sorted(p for p in meta.rglob('*') if p.is_file() and p!=out)
rows=[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for p in paths]
out.write_text(json.dumps({'schema_version':1,'scope':'Owned Lean source and every owned META file, excluding only this manifest itself.','source_commit':commit,'entry_count':len(rows),'entries':rows},indent=2)+'\n')
assert len({r['path'] for r in rows})==len(rows)
for r in rows:
 p=root/r['path'];assert hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256'] and p.stat().st_size==r['bytes']
print(json.dumps({'manifest_sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'entry_count':len(rows),'owned_file_count':len(rows)+1}))

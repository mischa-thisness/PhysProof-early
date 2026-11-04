from pathlib import Path
import hashlib
import json

root = Path.cwd()
meta = root / 'META/codex-grid-three-box-cluster-coherent-region-classification-2026-11-04'
manifest = meta / 'artifact-manifest.json'
source = root / 'PhysProof/Targets/GridThreeBoxClusterCoherentRegionClassification.lean'
paths = [source] + sorted(p for p in meta.rglob('*') if p.is_file() and p != manifest)
rows = [
    {'path': str(p.relative_to(root)), 'bytes': p.stat().st_size,
     'sha256': hashlib.sha256(p.read_bytes()).hexdigest()}
    for p in paths
]
manifest.write_text(json.dumps({
    'schema': 'physproof-owned-file-sha256-v1',
    'coverage': 'Owned Lean source and every owned META file, excluding only this manifest.',
    'excluded': str(manifest.relative_to(root)),
    'entry_count': len(rows),
    'files': rows,
}, indent=2) + '\n')
actual = {str(p.relative_to(root)) for p in paths}
assert actual == {r['path'] for r in rows}
for r in rows:
    p = root / r['path']
    assert p.stat().st_size == r['bytes']
    assert hashlib.sha256(p.read_bytes()).hexdigest() == r['sha256']
print(json.dumps({'entries': len(rows), 'owned_files_including_manifest': len(rows) + 1,
                  'manifest_sha256': hashlib.sha256(manifest.read_bytes()).hexdigest()}))

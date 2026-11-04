"""Revalidate pins, package commit output, then hash every owned artifact except this manifest."""
from pathlib import Path
import gzip
import hashlib
import json
import re
import subprocess

root = Path.cwd()
task = 'codex-grid-three-box-cluster-region-recovery-2026-11-04'
meta = root / 'META' / task
sha = lambda data: hashlib.sha256(data).hexdigest()
source = root / 'PhysProof/Targets/GridThreeBoxClusterRegionRecovery.lean'
reading = json.loads((meta / 'imports-and-reading.json').read_text())
for item in reading['manuals'] + reading['dependencies']:
    assert sha((root / item['path']).read_bytes()) == item['sha256'], item['path']
protected = json.loads((meta / 'protected-inputs.json').read_text())
for item in protected['paths']:
    assert sha((root / item['path']).read_bytes()) == item['sha256'], item['path']
    assert (root / item['path']).read_bytes() == subprocess.check_output(
        ['git', 'show', '8dc19002ae89863d4513cb9e8e46e5d9bcc504d9:' + item['path']], cwd=root)
assert source.read_bytes() == (meta / 'source-attempt-2.target.lean.txt').read_bytes()
assert sha(source.read_bytes()) == '0d5c1a4e222517cf8013c0be6cfa67a9d40e67ddbd6be436ec2238024bca67b3'
source_commit = json.loads((meta / 'source-commit.json').read_text())
assert source_commit['signature_status'] == 'G'
assert source_commit['owned_changed_paths'] == [str(source.relative_to(root))]
storage = json.loads((meta / 'storage.json').read_text())
path = meta / 'source-commit.log'
data = path.read_bytes() if path.exists() else gzip.decompress(Path(str(path) + '.gz').read_bytes())
zipped = gzip.compress(data, mtime=0)
Path(str(path) + '.gz').write_bytes(zipped)
row = {'original': path.name, 'compressed': path.name + '.gz', 'raw_sha256': sha(data),
       'raw_bytes': len(data), 'gzip_sha256': sha(zipped), 'gzip_bytes': len(zipped),
       'roundtrip_exact': gzip.decompress(zipped) == data,
       'trailing_whitespace_lines_preserved': sum(bool(re.search(rb'[\t ]+$', line)) for line in data.splitlines())}
storage['lossless_artifacts'] = [x for x in storage['lossless_artifacts'] if x['original'] != path.name] + [row]
for item in storage['lossless_artifacts']:
    blob = (meta / item['compressed']).read_bytes()
    assert sha(blob) == item['gzip_sha256']
    original = gzip.decompress(blob)
    assert sha(original) == item['raw_sha256'] and len(original) == item['raw_bytes']
    path = meta / item['original']
    if path.exists():
        assert path.read_bytes() == original
        path.unlink()
storage['plain_raw_removal'] = 'Raw streams compressed losslessly after all three final reviews; exact gzip and hash identity retained.'
(meta / 'storage.json').write_text(json.dumps(storage, indent=2) + '\n')
manifest_path = meta / 'artifact-manifest.json'
files = [source] + sorted(p for p in meta.rglob('*') if p.is_file() and p != manifest_path)
rows = [{'path': str(p.relative_to(root)), 'sha256': sha(p.read_bytes()), 'bytes': p.stat().st_size} for p in files]
manifest = {'schema_version': 1, 'scope': 'Owned Lean source and every owned META file, excluding only this manifest itself.',
            'source_commit': source_commit['commit'], 'entry_count': len(rows), 'entries': rows}
manifest_path.write_text(json.dumps(manifest, indent=2) + '\n')
for item in rows:
    data = (root / item['path']).read_bytes()
    assert sha(data) == item['sha256'] and len(data) == item['bytes']
assert {x['path'] for x in rows} == {str(p.relative_to(root)) for p in [source] + list(meta.rglob('*')) if p.is_file() and p != manifest_path}
print(json.dumps({'manifest_sha256': sha(manifest_path.read_bytes()), 'manifest_entries': len(rows),
                  'total_owned_files_including_manifest': len(rows) + 1,
                  'lossless_gzip_roundtrips': len(storage['lossless_artifacts']),
                  'manual_dependency_pins': len(reading['manuals']) + len(reading['dependencies']),
                  'protected_inputs': len(protected['paths']), 'source_commit': source_commit['commit']}))

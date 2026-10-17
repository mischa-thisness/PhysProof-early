#!/usr/bin/env python3
"""Archive this task's raw logs, including failures, and verify all members."""
import hashlib
import json
import pathlib
import tarfile

meta = pathlib.Path(__file__).parent
files = sorted(p for p in meta.iterdir() if p.is_file() and
               (p.name.endswith(('.log', '.console', '.exit', '.target', '.stderr')) or (p.name.startswith('build-') and p.name.endswith('.txt'))))
archive = meta / 'logs.tar.gz'
records = [{'path': p.name, 'sha256': hashlib.sha256(p.read_bytes()).hexdigest(),
            'bytes': p.stat().st_size} for p in files]
with tarfile.open(archive, 'w:gz') as tar:
    for path in files:
        tar.add(path, arcname=path.name)
with tarfile.open(archive) as tar:
    assert sorted(tar.getnames()) == sorted(row['path'] for row in records)
    for row in records:
        raw = tar.extractfile(row['path']).read()
        assert len(raw) == row['bytes']
        assert hashlib.sha256(raw).hexdigest() == row['sha256']
manifest = {'archive': archive.name, 'archive_sha256': hashlib.sha256(archive.read_bytes()).hexdigest(),
            'members': {r['path']: r['sha256'] for r in records},
            'member_bytes': {r['path']: r['bytes'] for r in records}}
(meta / 'logs-manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
print('PASS:', len(records), 'archived raw logs; every member hash verified')

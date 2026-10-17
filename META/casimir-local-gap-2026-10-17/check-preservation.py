#!/usr/bin/env python3
"""Read-only reproduction from this worktree root."""
import hashlib
import json
import pathlib
import subprocess

meta = pathlib.Path(__file__).parent
receipt = json.loads((meta / 'preservation.json').read_text())
for path, record in receipt['files'].items():
    current = pathlib.Path(path).read_bytes()
    base = subprocess.check_output(['git', 'show', receipt['base'] + ':' + path])
    assert current == base, path
    assert hashlib.sha256(current).hexdigest() == record['sha256'], path
all_sources = json.loads((meta / 'all-predecessor-sources.json').read_text())
assert all_sources['base'] == receipt['base']
paths = subprocess.check_output(['git', 'ls-tree', '-r', '--name-only', receipt['base'], 'PhysProof/']).decode().splitlines()
paths = [p for p in paths if p.endswith('.lean')]
assert len(paths) == all_sources['existing_lean_files_checked']
for path in paths:
    assert pathlib.Path(path).read_bytes() == subprocess.check_output(['git', 'show', receipt['base'] + ':' + path]), path
for name in ['target-build-receipt.json', 'full-build-receipt.json']:
    p = meta / name
    if not p.exists():
        continue
    build = json.loads(p.read_text())
    for path, digest in build['source_sha256'].items():
        assert hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest() == digest, path
    assert build.get('exit', build.get('exit_code')) == 0, name
print('PASS: unchanged predecessor, old data, root and toolchain; final source hashes')

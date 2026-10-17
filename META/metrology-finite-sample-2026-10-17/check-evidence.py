#!/usr/bin/env python3
"""Read-only final-source/full-build/archive binding check from worktree root."""
import hashlib
import json
import pathlib
import re
import tarfile

meta = pathlib.Path(__file__).parent
sha = lambda raw: hashlib.sha256(raw).hexdigest()
receipt = json.loads((meta / 'full-build-receipt.json').read_text())
validation = json.loads((meta / 'validation.json').read_text())
manifest = json.loads((meta / 'logs-manifest.json').read_text())
assert receipt['exit'] == 0 and receipt['source_frozen'] is True
assert validation['source_frozen'] is True
assert receipt['source_sha256'] == validation['source_sha256']
for path, digest in receipt['source_sha256'].items():
    assert sha(pathlib.Path(path).read_bytes()) == digest, path
    assert (meta / ('frozen-' + pathlib.Path(path).name + '.txt')).read_bytes() == pathlib.Path(path).read_bytes()
expected_targets = {'PhysProof'} | {p[:-5].replace('/', '.') for p in receipt['source_sha256']}
assert receipt['command'][:2] == ['bash', 'scripts/lake-build.sh']
assert set(receipt['command'][2:]) == expected_targets
full = validation['full_build']
assert full['exit'] == 0 and full['command'] == receipt['command']
assert receipt['log'] == full['attempt'] + '.log'
archive = meta / manifest['archive']
assert sha(archive.read_bytes()) == manifest['archive_sha256']
with tarfile.open(archive) as tar:
    names = tar.getnames()
    assert len(names) == len(set(names))
    assert set(names) == set(manifest['members'])
    blobs = {}
    for name, digest in manifest['members'].items():
        member = tar.getmember(name)
        assert member.isfile(), name
        raw = tar.extractfile(member).read()
        assert sha(raw) == digest, name
        assert len(raw) == manifest['member_bytes'][name], name
        blobs[name] = raw
log_bytes = blobs[receipt['log']]
assert sha(log_bytes) == receipt['log_sha256']
log = log_bytes.decode()
assert blobs[receipt['log'] + '.exit'].decode().strip() == '0'
assert blobs[receipt['log'] + '.target'].decode().strip().split() == receipt['command'][2:]
jobs = re.findall(r'Build completed successfully \((\d+) jobs\)', log)
assert jobs and int(jobs[-1]) == receipt['jobs'] == full['jobs']
assert 'All linting checks passed!' in log and full['root_linter_errors'] == 0
print(json.dumps({'result': 'PASS', 'final_source_sha256': receipt['source_sha256'],
                  'full_log': receipt['log'], 'jobs': full['jobs'],
                  'archive_sha256': manifest['archive_sha256'],
                  'verified_members': len(manifest['members'])}, indent=2))

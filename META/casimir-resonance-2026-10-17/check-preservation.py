#!/usr/bin/env python3
import hashlib
import json
import pathlib
import subprocess

m = pathlib.Path(__file__).parent
r = json.loads((m / 'preservation.json').read_text())
before = subprocess.check_output(['git', 'show', r['base'] + ':' + r['path']])
after = pathlib.Path(r['path']).read_bytes()
assert before == after and hashlib.sha256(after).hexdigest() == r['sha256']
v = json.loads((m / 'validation.json').read_text())
for path, digest in v['source_sha256'].items():
    assert hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest() == digest
print('PASS: original Casimir/QHE source bytes and final source hashes')

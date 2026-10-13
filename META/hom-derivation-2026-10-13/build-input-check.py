#!/usr/bin/env python3
"""Bind the original dirty-input wrapper receipt to the signed source commit."""
import hashlib
import io
import json
import pathlib
import subprocess
import tarfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / 'META/hom-derivation-2026-10-13'
SOURCE = '5716ef0f720aae44f8e5d85c6db017d2ff416a7a'
status = json.loads((OUT / 'build-status-original.json').read_text())
raw = subprocess.check_output(['git','archive',SOURCE,'--','PhysProof','PhysProof.lean',
                               'lean-toolchain','lake-manifest.json'],cwd=ROOT)
with tarfile.open(fileobj=io.BytesIO(raw)) as archive:
    inputs = {m.name: archive.extractfile(m).read() for m in archive.getmembers()
              if m.isfile() and ((m.name.startswith('PhysProof/') and m.name.endswith('.lean'))
                                 or m.name in ('PhysProof.lean','lean-toolchain','lake-manifest.json'))}

def fingerprint(mapping):
    h = hashlib.sha256()
    # Match pathlib.Path component ordering used by scripts/build-status.py.
    for name in sorted(mapping, key=pathlib.PurePosixPath):
        h.update(name.encode())
        h.update(mapping[name])
    return h.hexdigest()

current_names = {str(p.relative_to(ROOT)) for p in (ROOT / 'PhysProof').rglob('*.lean')}
current_names.update(['PhysProof.lean','lean-toolchain','lake-manifest.json'])
current = {name:(ROOT / name).read_bytes() for name in current_names}
assert inputs == current, 'Signed source inputs differ from current checked input set'
actual = fingerprint(inputs)
assert actual == status['source_fingerprint']
assert status['state'] == 'passed' and status['exit_code'] == 0
assert status['target'] == '' and status['inputs_unchanged'] is True
assert status['revision'] == 'add8b652ac539b04de6490baabed89bc7f7070ca'
assert status['sources_clean'] is False
log = (OUT / 'build-full.log').read_bytes()
assert b'Build completed successfully (9055 jobs).' in log
original_log_matches = None
if (ROOT / '.last-build-output').is_file():
    original_log_matches = log == (ROOT / '.last-build-output').read_bytes()
    assert original_log_matches
lakefile = subprocess.check_output(['git','show',SOURCE+':lakefile.toml'],cwd=ROOT)
assert lakefile == (ROOT / 'lakefile.toml').read_bytes()
print(json.dumps({
    'status':'PASS', 'source_commit':SOURCE,
    'original_build_revision':status['revision'], 'original_sources_clean':False,
    'inputs_unchanged_during_build':True, 'full_build_exit_code':0,
    'fingerprint_input_count':len(inputs), 'source_fingerprint':actual,
    'archive_inputs_equal_current':True,
    'fingerprint_scope':'PhysProof/**/*.lean, PhysProof.lean, lean-toolchain, lake-manifest.json; exact scripts/build-status.py algorithm',
    'additional_lakefile_sha256':hashlib.sha256(lakefile).hexdigest(),
    'full_build_log_sha256':hashlib.sha256(log).hexdigest(),
    'full_build_log_matches_original_wrapper_output':original_log_matches,
    'binding':'Build ran on base plus owned uncommitted source; signed source commit contains exactly the same complete fingerprint input set. No rebuild asserted or required.',
    'limits':'Private reused cache and standard local wrapper; no fresh kernel replay or fresh dependency bootstrap claimed'
},indent=2))

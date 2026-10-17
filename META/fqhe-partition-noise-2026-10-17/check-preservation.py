#!/usr/bin/env python3
"""Verify pre-existing FQHE source bytes survive exactly after removing additions."""
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]
BASE = '5dd1fec875bca46e4a78c1936f4999d69168072e'
FILE = 'PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean'
old = subprocess.check_output(['git', 'show', f'{BASE}:{FILE}'], cwd=ROOT)
new = (ROOT / FILE).read_bytes()
new_import = b'import PhysProof.Physics.CondensedMatter.PartitionNoise\n'
start_marker = b'/-! ## Conditional finite-window partition-noise bridge\n'
end_marker = b'end FQHEPartitionNoiseBridge\n\n'
assert new.count(new_import) == 1, 'new import must occur exactly once'
assert new.count(start_marker) == new.count(end_marker) == 1, 'bridge markers must be unique'
a, b = new.index(start_marker), new.index(end_marker) + len(end_marker)
assert a < b, 'bridge marker order'
restored = (new[:a] + new[b:]).replace(new_import, b'', 1)
assert restored == old, 'pre-existing source changed'
result = {
    'check': 'exact byte preservation after removing one new import and appended bridge',
    'status': 'pass',
    'base': BASE,
    'file': FILE,
    'base_sha256': hashlib.sha256(old).hexdigest(),
    'restored_sha256': hashlib.sha256(restored).hexdigest(),
    'current_sha256': hashlib.sha256(new).hexdigest(),
    'existing_declarations': len(re.findall(rb'^(?:noncomputable )?(?:def|theorem) ', old, re.M)),
    'preserved': 'all old imports, data, types, proofs, citations, comments and guards byte-for-byte',
}
print(json.dumps(result, indent=2))

#!/usr/bin/env python3
"""Reproduce the wrapper build with before/after hashes for the two owned sources."""
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
SOURCES = [
    'PhysProof/Physics/Quantum/BranchingStateFidelity.lean',
    'PhysProof/Validation/QuantumInfo/QDBranchingBBridge.lean',
]
ATTEMPT = 'build-16-full'
ARGV = [
    'bash', 'scripts/lake-build.sh', 'PhysProof',
    'PhysProof.Physics.Quantum.BranchingStateFidelity',
    'PhysProof.Validation.QuantumInfo.QDBranchingBBridge',
]

def hashes():
    return {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in SOURCES}

def now():
    return datetime.now(timezone.utc).isoformat()

before = hashes()
(META / 'source-before-full.json').write_text(json.dumps(before, indent=2) + '\n')
env = os.environ.copy()
env.pop('PHYSPROOF_SESSION_ID', None)
env.update({
    'PHYSPROOF_AGENT': 'codex-branching-fidelity',
    'PHYSPROOF_INVESTIGATION_ID': 'branching-state-fidelity-2026-10-17',
    'PHYSPROOF_COORDINATION_ROLE': 'worker',
    'LAKE_NO_EMIT': '1',
    'LAKE_BUILD_LOG': str((META / (ATTEMPT + '.log')).relative_to(ROOT)),
})
start = now()
with (META / (ATTEMPT + '-console.log')).open('w') as output:
    proc = subprocess.run(ARGV, cwd=ROOT, env=env, stdout=output, stderr=subprocess.STDOUT)
after = hashes()
(META / 'source-after-full.json').write_text(json.dumps(after, indent=2) + '\n')
log = (META / (ATTEMPT + '.log')).read_text()
match = re.search(r'Build completed successfully \((\d+) jobs\)', log)
receipt = {
    'attempt': ATTEMPT,
    'command': ' '.join(ARGV),
    'argv': ARGV,
    'cwd': str(ROOT),
    'environment': {key: env[key] for key in [
        'PHYSPROOF_AGENT', 'PHYSPROOF_INVESTIGATION_ID', 'PHYSPROOF_COORDINATION_ROLE',
        'LAKE_NO_EMIT', 'LAKE_BUILD_LOG']},
    'PHYSPROOF_SESSION_ID': 'unset',
    'base_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
    'started_at': start,
    'finished_at': now(),
    'exit': proc.returncode,
    'jobs': int(match.group(1)) if match else None,
    'source_sha256': before,
    'source_after_sha256': after,
    'source_frozen': before == after,
    'raw_log': ATTEMPT + '.log',
    'raw_log_sha256': hashlib.sha256((META / (ATTEMPT + '.log')).read_bytes()).hexdigest(),
    'raw_console_log': ATTEMPT + '-console.log',
    'local_cached_build': True,
    'clean_room_replay': False,
}
(META / 'full-build-receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
print(json.dumps({k: receipt[k] for k in ['attempt', 'exit', 'jobs', 'source_frozen']}))
sys.exit(proc.returncode or (0 if before == after and match else 1))

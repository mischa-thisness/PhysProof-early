#!/usr/bin/env python3
"""Capture a source-stable, incremental ScalarJointSpectralGap wrapper build."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
BUILD_ROOT = ROOT / '.lake/scalarfield-preview'
TARGET = 'PhysProof.Physics.QFT.FreeField.ScalarJointSpectralGap'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def inputs():
    paths = list((BUILD_ROOT / 'PhysProof').rglob('*.lean'))
    paths += [BUILD_ROOT / p for p in ['PhysProof.lean', 'lean-toolchain',
                                       'lakefile.toml', 'lake-manifest.json']]
    return {str(p.relative_to(BUILD_ROOT)): sha(p) for p in sorted(paths) if p.is_file()}

def main():
    name = sys.argv[1]
    log = META / (name + '.log')
    env = dict(os.environ)
    env.pop('PHYSPROOF_SESSION_ID', None)
    env.update(ELAN_TOOLCHAIN='leanprover/lean4:v4.36.0-rc1',
               PHYSPROOF_AGENT='Codex ScalarField compatibility worker',
               PHYSPROOF_INVESTIGATION_ID='lean436-scalar-joint-gap-port-2026-10-23',
               LAKE_NO_EMIT='1', LAKE_QUIET='1', LEAN_NUM_THREADS='2',
               LAKE_LOCK_WAIT='60', LAKE_BUILD_LOG=str(log))
    command = ['bash', str(ROOT / 'scripts/lake-build.sh'), TARGET]
    before = inputs()
    receipt = {
        'command': command, 'cwd': str(BUILD_ROOT),
        'head': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
        'environment': {k: env[k] for k in ['ELAN_TOOLCHAIN', 'PHYSPROOF_AGENT',
                        'PHYSPROOF_INVESTIGATION_ID', 'LAKE_NO_EMIT', 'LAKE_QUIET',
                        'LEAN_NUM_THREADS', 'LAKE_LOCK_WAIT', 'LAKE_BUILD_LOG']},
        'started_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'inputs_before': before, 'wrapper_sha256': sha(ROOT / 'scripts/lake-build.sh'),
        'scope': 'Incremental local compilation using a private dependency cache. '
                 'This is not a clean build, integrated validation, or multi-kernel replay.'}
    destination = META / (name + '-receipt.json')
    destination.write_text(json.dumps(receipt, indent=2) + '\n')
    start = time.monotonic()
    with (META / (name + '-console.log')).open('w') as out:
        run = subprocess.run(command, cwd=BUILD_ROOT, env=env, stdout=out, stderr=subprocess.STDOUT)
    after = inputs()
    receipt.update(finished_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                   elapsed_seconds=time.monotonic() - start, exit_code=run.returncode,
                   inputs_after=after, inputs_stable=before == after,
                   log_sha256=sha(log) if log.exists() else None)
    destination.write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({k: receipt[k] for k in ['exit_code', 'elapsed_seconds', 'inputs_stable']}))
    assert before == after, 'Build inputs changed during compilation'
    return run.returncode

if __name__ == '__main__':
    raise SystemExit(main())

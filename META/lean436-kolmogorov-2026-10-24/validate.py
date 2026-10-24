#!/usr/bin/env python3
"""Record a bounded private target build; no shared or donor writes."""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
TARGET = 'PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable'
DONOR = Path('/home/mischa/.codex/worktrees/lean436-scan-structure/PhysProof/.lake/preview')

def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def inputs():
    paths = sorted((ROOT / 'PhysProof').rglob('*.lean'))
    paths += [ROOT / p for p in ['PhysProof.lean', 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json']]
    return {str(p.relative_to(ROOT)): sha(p) for p in paths}

def save(name, value):
    (META / name).write_text(json.dumps(value, indent=2) + '\n')

def preflight():
    pins = {}
    for entry in json.loads((ROOT / 'lake-manifest.json').read_text())['packages']:
        package = ROOT / '.lake/packages' / entry['name']
        pins[entry['name']] = {
            'expected': entry['rev'],
            'head': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=package, text=True).strip(),
            'tracked_status': subprocess.check_output(['git', 'status', '--porcelain', '--untracked-files=no'], cwd=package, text=True),
        }
    links = {str(p.relative_to(ROOT)): os.readlink(p) for p in (ROOT / '.lake').rglob('*') if p.is_symlink()}
    for p, value in links.items():
        if not (ROOT / p).resolve().is_relative_to(ROOT):
            raise RuntimeError(f'External symlink: {p} -> {value}')
    assert all(v['head'] == v['expected'] and not v['tracked_status'] for v in pins.values())
    save('preflight.json', {'pins': pins, 'symlinks': links, 'base': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(), 'donor': str(DONOR), 'cached_build_only': True})

def build(label):
    before = inputs()
    head = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    env = os.environ.copy()
    env.pop('PHYSPROOF_SESSION_ID', None)
    settings = dict(ELAN_TOOLCHAIN='leanprover/lean4:v4.36.0-rc1', PHYSPROOF_AGENT='Codex kernel verification worker', PHYSPROOF_INVESTIGATION_ID='lean436-kolmogorov-2026-10-24', LAKE_NO_EMIT='1', LAKE_QUIET='1', LEAN_NUM_THREADS='2', LAKE_LOCK_WAIT='60', LAKE_BUILD_LOG=str(META / (label + '.log')))
    env.update(settings)
    cmd = ['bash', str(ROOT / 'scripts/lake-build.sh'), TARGET]
    start = time.monotonic()
    utc = datetime.datetime.now(datetime.timezone.utc).isoformat()
    with (META / (label + '-console.log')).open('w') as output:
        result = subprocess.run(cmd, cwd=ROOT, env=env, stdout=output, stderr=subprocess.STDOUT, timeout=1200)
    after = inputs()
    final_head = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    record = dict(command=cmd, cwd=str(ROOT), environment=settings, started_at=utc, elapsed_seconds=time.monotonic()-start, exit_code=result.returncode, head_before=head, head_after=final_head, source_before=before, source_after=after, inputs_unchanged=before == after and head == final_head, log_sha256=sha(META / (label + '.log')))
    save(label + '-receipt.json', record)
    print(json.dumps({k:v for k,v in record.items() if k not in ['source_before','source_after']}))
    if not record['inputs_unchanged']:
        raise RuntimeError('Build inputs changed')
    raise SystemExit(result.returncode)

if __name__ == '__main__':
    if sys.argv[1] == 'preflight':
        preflight()
    elif sys.argv[1] == 'build':
        build(sys.argv[2])

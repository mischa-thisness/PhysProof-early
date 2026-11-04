from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import sys
import time

root = Path.cwd()
task = 'codex-grid-three-box-cluster-marginals-2026-11-03'
meta = root / 'META' / task
attempt = int(sys.argv[1])
sources = {
    'physics': 'PhysProof/Physics/Quantum/GridLocalExpectations.lean',
    'target': 'PhysProof/Targets/GridThreeBoxClusterMarginals.lean',
}
records = {}
for kind, path in sources.items():
    snapshot = meta / f'source-attempt-{attempt}.{kind}.lean.txt'
    if snapshot.exists():
        raise SystemExit(f'Refusing to overwrite {snapshot}')
    snapshot.write_bytes((root / path).read_bytes())
    records[kind] = {
        'path': path, 'snapshot': snapshot.name,
        'sha256': hashlib.sha256(snapshot.read_bytes()).hexdigest(),
    }
raw = meta / f'build-attempt-{attempt}.log'
identity = {
    'PHYSPROOF_AGENT': 'codex',
    'PHYSPROOF_INVESTIGATION_ID': task,
    'PHYSPROOF_COORDINATION_ROLE': 'worker',
    'LAKE_NO_EMIT': '1',
}
env = os.environ.copy()
env.pop('PHYSPROOF_SESSION_ID', None)
env.update(identity)
env['LAKE_BUILD_LOG'] = str(raw)
command = ['bash', 'scripts/lake-build.sh',
           'PhysProof.Physics.Quantum.GridLocalExpectations',
           'PhysProof.Targets.GridThreeBoxClusterMarginals']
start = datetime.datetime.now(datetime.timezone.utc)
clock = time.monotonic()
with (meta / f'wrapper-attempt-{attempt}.log').open('w') as output:
    proc = subprocess.run(command, env=env, stdout=output, stderr=subprocess.STDOUT)
(meta / f'build-attempt-{attempt}.exit').write_text(str(proc.returncode) + '\n')
receipt = {
    'attempt': attempt, 'cwd': str(root),
    'base': 'a9970749a25249fbaf92407f886d098ea8580664',
    'command': command, 'identity': identity, 'PHYSPROOF_SESSION_ID': 'unset',
    'started_utc': start.isoformat(),
    'finished_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'elapsed_seconds': round(time.monotonic() - clock, 3),
    'exit_code': proc.returncode, 'sources': records,
    'raw_log': raw.name, 'raw_log_sha256': hashlib.sha256(raw.read_bytes()).hexdigest(),
    'raw_log_bytes': raw.stat().st_size,
}
(meta / f'attempt-{attempt}.json').write_text(json.dumps(receipt, indent=2) + '\n')
print(json.dumps(receipt))
lines = raw.read_text().splitlines()
for index, line in enumerate(lines):
    if line.startswith(('error:', 'warning:')) and any(path in line for path in sources.values()):
        print('\n'.join(lines[index:index + 15]))
print('\n'.join(lines[-6:]))
sys.exit(proc.returncode)

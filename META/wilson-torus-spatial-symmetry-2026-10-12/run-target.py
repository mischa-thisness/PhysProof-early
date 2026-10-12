"""Run only after the integrator grants the compiler slot; retain every attempt."""
from pathlib import Path
import datetime
import hashlib
import json
import os
import subprocess
import sys

ROOT = Path('/home/mischa/.codex/worktrees/wilson-torus-spatial-symmetry/PhysProof')
META = ROOT / 'META/wilson-torus-spatial-symmetry-2026-10-12'
SOURCE = ROOT / 'PhysProof/Physics/QFT/Constructive/WilsonTorusSymmetry.lean'
SESSION = '952'
CANONICAL = Path('/home/mischa/projects/PhysProof')
TARGET = 'PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry'


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    attempt = int(sys.argv[1])
    assert attempt > 0
    assert Path.cwd() == ROOT
    assert (CANONICAL / '.session-number').read_text().strip() == SESSION
    assert (ROOT / '.lake').is_dir() and not (ROOT / '.lake').is_symlink()
    assert subprocess.check_output(['git', 'branch', '--show-current'], text=True).strip() == \
        'codex/wilson-torus-spatial-symmetry'
    stem = META / f'build-{attempt:02}'
    for suffix in ('.command.json', '.source.lean.txt', '.log', '.console.log'):
        assert not Path(str(stem) + suffix).exists()
    before = SOURCE.read_bytes()
    Path(str(stem) + '.source.lean.txt').write_bytes(before)
    Path(str(stem) + '.source.sha256').write_text(
        f'{digest(before)}  {SOURCE.relative_to(ROOT)}\n')
    env = os.environ.copy()
    env.pop('SESSION_ID', None)
    env.update(PHYSPROOF_AGENT='Codex torus-spatial-symmetry proof worker',
               PHYSPROOF_INVESTIGATION_ID='wilson-torus-spatial-symmetry-2026-10-12',
               PHYSPROOF_SESSION_ID=SESSION, LAKE_NO_EMIT='1',
               LAKE_BUILD_LOG=str(stem) + '.log')
    for key in ('LAKE_NO_LOCK', 'LAKE_QUIET'):
        env.pop(key, None)
    command = ['bash', 'scripts/lake-build.sh', TARGET]
    record = dict(command=command, cwd=str(ROOT),
                  environment={k: env.get(k) for k in (
                      'PHYSPROOF_AGENT', 'PHYSPROOF_INVESTIGATION_ID',
                      'PHYSPROOF_SESSION_ID', 'SESSION_ID', 'LAKE_NO_EMIT',
                      'LAKE_BUILD_LOG', 'LAKE_NO_LOCK', 'LAKE_QUIET')},
                  session_id=int(SESSION), source_sha256=digest(before),
                  head=subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip(),
                  canonical_session_observed_before_start=SESSION,
                  started_at=datetime.datetime.now(datetime.timezone.utc).isoformat())
    Path(str(stem) + '.command.json').write_text(json.dumps(record, indent=2) + '\n')
    with Path(str(stem) + '.console.log').open('wb') as console:
        result = subprocess.run(command, env=env, stdout=console, stderr=subprocess.STDOUT)
    assert SOURCE.read_bytes() == before, 'Source changed during compilation'
    print(f'attempt {attempt}: exit {result.returncode}', flush=True)
    print('\n'.join(Path(str(stem) + '.console.log').read_text().splitlines()[-65:]))
    return result.returncode


if __name__ == '__main__':
    raise SystemExit(main())

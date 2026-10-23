"""Run the normal deployment gates for this exact landed release, without copying credentials."""
from pathlib import Path
import argparse
import json
import os
import shlex
import subprocess

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser()
parser.add_argument('--run', default='01')
parser.add_argument('--port', default='8820')
args = parser.parse_args()
assert args.run.isdigit() and len(args.run) == 2
receipt = f'META/scalar-spectral-main-release-2026-10-22/full-build{args.run}-result.json'
assert (ROOT / receipt).is_file()
env = os.environ.copy()
env.pop('PHYSPROOF_SESSION_ID', None)
# Read only the two dashboard connection settings; never execute the source
# file or copy its other credentials/session settings into the release tree.
needed = {'PHYSPROOF_DASH_URL', 'PHYSPROOF_SYNC_KEY'}
for line in Path('/home/mischa/projects/PhysProof/.env').read_text().splitlines():
    key, sep, raw = line.strip().removeprefix('export ').partition('=')
    if sep and key in needed:
        values = shlex.split(raw, comments=True)
        assert len(values) == 1, 'Expected one dashboard configuration value'
        env[key] = values[0]
assert all(env.get(k) for k in needed), 'Missing dashboard connection configuration'
assert env['PHYSPROOF_DASH_URL'].rstrip('/') == 'https://physproof.thisness.us'
env.update(PHYSPROOF_AGENT='Codex user-authorized axiom release integrator',
           PHYSPROOF_INVESTIGATION_ID='scalar-spectral-main-release-2026-10-22',
           PHYSPROOF_COORDINATION_ROLE='integrator', LAKE_NO_EMIT='1',
           PHYSPROOF_SURFACE_RECEIPT=receipt,
           PHYSPROOF_SMOKE_PORT=args.port, REQUIRE_DASHBOARD_SYNC='1')
subprocess.run(['git', 'fetch', 'origin', 'main'], cwd=ROOT, check=True)
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT).strip()
landed = subprocess.check_output(['git', 'rev-parse', 'origin/main'], cwd=ROOT).strip()
assert revision == landed, 'Remote main advanced; reconcile and revalidate before deployment'
surface = json.loads(subprocess.check_output([
    'node', 'scripts/build-surface-receipt.mjs', '--check', '--receipt', receipt],
    cwd=ROOT, env=env))
assert surface['verified'] is True, 'Selected source-bound receipt must verify before deployment'
print('Deploying landed revision', revision.decode(), flush=True)
raise SystemExit(subprocess.call(['bash', 'scripts/deploy-dashboard.sh'], cwd=ROOT, env=env))

#!/usr/bin/env python3
"""Run the full preserved scan module once, recording frozen-source evidence."""
from pathlib import Path
import datetime, hashlib, json, os, subprocess, time
ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
PREVIEW = ROOT / '.lake/analysis-frontier-preview'
TARGET = 'PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks'
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def snapshot():
    paths = [*PREVIEW.joinpath('PhysProof').rglob('*.lean')]
    paths += [PREVIEW / n for n in ('PhysProof.lean', 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json')]
    return {str(p.relative_to(PREVIEW)): sha(p) for p in sorted(paths)}
def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()
command = ['bash', str(ROOT / 'scripts/lake-build.sh'), TARGET]
controls = {'ELAN_TOOLCHAIN': 'leanprover/lean4:v4.36.0-rc1',
    'PHYSPROOF_AGENT': 'Codex kernel verification worker',
    'PHYSPROOF_INVESTIGATION_ID': 'lean436-scan-checks-2026-10-23',
    'LAKE_NO_EMIT': '1', 'LAKE_QUIET': '1', 'LEAN_NUM_THREADS': '2',
    'LAKE_LOCK_WAIT': '60', 'LAKE_BUILD_LOG': str(META / 'full01.log')}
env = os.environ.copy(); env.update(controls); env.pop('PHYSPROOF_SESSION_ID', None)
receipt = {'schema_version': 1, 'scope': 'Cached full ScanChecks target only; not whole-project or strict kernel certification',
    'command': command, 'cwd': str(PREVIEW), 'environment': controls,
    'source_checkpoint': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
    'started_at': now(), 'source_sha256_before': snapshot()}
receipt_path = META / 'full01-command.json'
receipt_path.write_text(json.dumps(receipt, indent=2) + '\n')
started = time.monotonic()
with (META / 'full01-launch.log').open('w') as output:
    result = subprocess.run(command, cwd=PREVIEW, env=env, stdout=output, stderr=subprocess.STDOUT)
receipt.update(exit_code=result.returncode, finished_at=now(), elapsed_seconds=round(time.monotonic()-started, 3))
receipt['source_sha256_after'] = snapshot()
receipt['source_unchanged'] = receipt['source_sha256_before'] == receipt['source_sha256_after']
receipt['log_sha256'] = sha(META / 'full01.log')
receipt['passed'] = result.returncode == 0 and receipt['source_unchanged']
receipt_path.write_text(json.dumps(receipt, indent=2) + '\n')
print(json.dumps({k: receipt[k] for k in ('passed','exit_code','elapsed_seconds','source_unchanged')}, indent=2), flush=True)
raise SystemExit(0 if receipt['passed'] else 1)

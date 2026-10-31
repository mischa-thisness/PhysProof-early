#!/usr/bin/env python3
"""Bounded ordinary Lake trace acceptance of the transferred native Scan artifact."""
import hashlib, json, os, pathlib, signal, subprocess, time
root = pathlib.Path(__file__).resolve().parents[2]
out = pathlib.Path(__file__).resolve().parent
module = 'PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks'
target = root / '.lake/build/lib/lean' / (module.replace('.', '/') + '.olean')
source = root / (module.replace('.', '/') + '.lean')
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def head(): return subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=root, text=True).strip()
before = {'head': head(), 'source_sha256': sha(source), 'olean_sha256': sha(target)}
command = ['bash', 'scripts/lake-build.sh', module]
env = os.environ | {'LAKE_NO_EMIT': '1', 'LEAN_NUM_THREADS': '3',
 'PHYSPROOF_AGENT': 'Codex Lean 4.36 combined upgrade worker',
 'PHYSPROOF_INVESTIGATION_ID': 'lean436-combined-2026-10-23'}
env.pop('PHYSPROOF_SESSION_ID', None)
started = time.monotonic(); timed_out = False
with (out / 'build61-scan-acceptance.log').open('w') as log:
 proc = subprocess.Popen(command, cwd=root, env=env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
 try: code = proc.wait(timeout=60)
 except subprocess.TimeoutExpired:
  timed_out = True
  os.killpg(proc.pid, signal.SIGTERM)
  try: proc.wait(timeout=10)
  except subprocess.TimeoutExpired:
   os.killpg(proc.pid, signal.SIGKILL); proc.wait()
  code = 124
elapsed = time.monotonic() - started
after = {'head': head(), 'source_sha256': sha(source), 'olean_sha256': sha(target)}
r = {'scope': 'Lake cache/trace acceptance only; actual native computation is recorded by worker full01',
 'command': command, 'exit_code': code, 'timed_out': timed_out, 'timeout_seconds': 60,
 'elapsed_seconds': round(elapsed, 3), 'before': before, 'after': after,
 'inputs_and_olean_unchanged': before == after, 'passed': code == 0 and before == after}
(out / 'build61-scan-acceptance-command.json').write_text(json.dumps(r, indent=2) + '\n')
print(json.dumps(r, indent=2))
raise SystemExit(0 if r['passed'] else 1)

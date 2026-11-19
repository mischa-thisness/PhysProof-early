#!/usr/bin/env python3
"""Stored-bytes differential: base emit.sh (d1e7780fc) against the working one.

Runs every case of tests/test-emit-truncation-warning.py through both scripts,
each in its own throwaway sandbox (the test's Run class: fenced from the
canonical checkout, stub curl, no live delivery), and compares per case the
exit code, the type/target/message/analogy/analogy_conf/channel/depth of the
archived and sent events, and the activity.log lines without their clock
prefix. stderr is deliberately NOT compared: the warning is the only change.
A case that sets closed_stderr runs both scripts with stderr on a pipe whose
reader has gone.

    python3 META/claude-emit-truncation-stderr-warning-2026-11-16/differential.py
    python3 META/claude-emit-truncation-stderr-warning-2026-11-16/differential.py --control

--control moves the working script's cap to 550 first; the differential must
then report differences (it is the control that the comparison can see one).
Run from the repository root; needs the base commit in the local object store.
"""
import importlib.util
import subprocess
import sys
from pathlib import Path

BASE = 'd1e7780fc2626629b561abfc788240c4de5af4c3'
ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('trunc', ROOT / 'tests/test-emit-truncation-warning.py')
t = importlib.util.module_from_spec(spec)
spec.loader.exec_module(t)

new = t.EMIT.read_text(encoding='utf-8')
if '--control' in sys.argv:
    assert new.count('_EMIT_MESSAGE_CAP=600') == 1
    new = new.replace('_EMIT_MESSAGE_CAP=600', '_EMIT_MESSAGE_CAP=550')
base = subprocess.run(['git', '-C', str(ROOT), 'show', f'{BASE}:scripts/emit.sh'],
                      capture_output=True, text=True, check=True).stdout
KEEP = ('type', 'target', 'message', 'analogy', 'analogy_conf', 'channel', 'depth')


def view(run):
    strip = lambda e: {k: e.get(k) for k in KEEP}
    return dict(rc=run.returncode, events=[strip(e) for e in run.events],
                sent=[strip(e) for e in run.sent], log=[line.split('] ', 1)[1] for line in run.log])


differing = []
for name, fn in t.CASES.items():
    argv, env, db, exp = fn()
    closed = exp.get('closed_stderr', False)  # broken_stderr_pipe: stderr's reader is gone in both runs
    a, b = view(t.Run(base, argv, env, db, closed)), view(t.Run(new, argv, env, db, closed))
    print(f'{name}: {"identical" if a == b else "DIFFERENT"} '
          f'(archived={len(b["events"])}, sent={len(b["sent"])}, log_lines={len(b["log"])})')
    if a != b:
        differing.append(name)
print(f'cases differing: {len(differing)} of {len(t.CASES)}')
sys.exit(1 if differing else 0)

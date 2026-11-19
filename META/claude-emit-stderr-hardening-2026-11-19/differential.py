#!/usr/bin/env python3
"""Base-vs-HEAD differential for the session-1062 stderr hardening of scripts/emit.sh.

Base is scripts/emit.sh at 1b787c6a0 (read from the object store); HEAD is the
working scripts/emit.sh. Every run uses the throwaway sandboxes of the two
test files (GIT_CEILING_DIRECTORIES fence, stub curl, no live delivery).

Part 1, live stderr, every case of tests/test-emit-stderr-robustness.py.
  Compared per case: exit code, stdout, the archived events, the payloads
  sent to the stub transport and the queued payloads (each without the
  per-run event_id and timestamp), and the activity.log lines without their
  clock prefix ("stored"); and, separately, the stderr text. Expected: stored
  identical in every case; stderr identical in every case except
  stale_marker_ignored, where base hides the offline block behind a marker
  planted for its PID and HEAD prints it (the one deliberate difference).
  Also reported: whether each side left /tmp/physproof-emit-offline-warned.<pid>
  (the runs delete what they find, so nothing is left behind).
Part 2, dead stderr reader, the same cases. Reported per side: exit code,
  events archived, payloads sent. Expected: HEAD's stored view equals its
  Part 1 stored view in every case. Base is shown for the record.
Part 3, live stderr, every case of tests/test-emit-truncation-warning.py
  (its own sandbox: online, 503 stub, no schema checker). Compared: exit
  code, stdout, stderr, the archived and sent events without event_id and
  timestamp, and the log lines without the clock. Expected: identical in all.

    python3 META/claude-emit-stderr-hardening-2026-11-19/differential.py
    python3 META/claude-emit-stderr-hardening-2026-11-19/differential.py --control depth
    python3 META/claude-emit-stderr-hardening-2026-11-19/differential.py --control stderr

--control depth moves HEAD's default depth from 2 to 3 (a stored-bytes change);
--control stderr rewords HEAD's offline footer (a stderr-only change). Each
control must make the run report unexpected differences and exit 1: that is
the evidence the comparison can see each kind of change.
Run from the repository root; needs the base commit in the local object store.
"""
import importlib.util
import subprocess
import sys
from pathlib import Path

BASE = '1b787c6a04d9279f7cc454d5af729be79507563d'
ROOT = Path(__file__).resolve().parents[2]


def load(name, rel):
    spec = importlib.util.spec_from_file_location(name, ROOT / rel)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


s = load('stderr_robustness', 'tests/test-emit-stderr-robustness.py')
t = load('truncation', 'tests/test-emit-truncation-warning.py')

new = s.EMIT.read_text(encoding='utf-8')
control = sys.argv[sys.argv.index('--control') + 1] if '--control' in sys.argv else None
if control == 'depth':
    assert new.count('DEPTH="${4:-2}"') == 1
    new = new.replace('DEPTH="${4:-2}"', 'DEPTH="${4:-3}"')
elif control == 'stderr':
    footer = 'this warning prints once per process.)'
    assert new.count(footer) == 1
    new = new.replace(footer, 'this warning prints once per PID.)')
elif control is not None:
    sys.exit(f'unknown control {control!r}')
base = subprocess.run(['git', '-C', str(ROOT), 'show', f'{BASE}:scripts/emit.sh'],
                      capture_output=True, text=True, check=True).stdout

VOLATILE = ('event_id', 'timestamp')
strip = lambda e: {k: v for k, v in e.items() if k not in VOLATILE}
unclock = lambda lines: [s.CLOCK.sub('', line, count=1) for line in lines]


def stored(run):
    return dict(rc=run.returncode, stdout=run.stdout, events=[strip(e) for e in run.events],
                sent=[strip(e) for e in run.sent], queue=[strip(e) for e in run.queue], log=unclock(run.log))


unexpected = []
print('Part 1: live stderr, stderr-robustness cases')
live_head = {}
for name, fn in s.CASES.items():
    args, opts, _ = fn()
    a, b = s.Run(base, args, **opts), s.Run(new, args, **opts)
    live_head[name] = stored(b)
    same_stored = stored(a) == stored(b)
    same_stderr = a.stderr == b.stderr
    expect_stderr = name != 'stale_marker_ignored'
    print(f'  {name}: stored {"identical" if same_stored else "DIFFERENT"}, '
          f'stderr {"identical" if same_stderr else "different"} (expected {"identical" if expect_stderr else "different"}), '
          f'/tmp marker base={a.tmp_marker} head={b.tmp_marker}, '
          f'rc={b.returncode} archived={len(b.events)} sent={len(b.sent)} queued={len(b.queue)}')
    if not same_stored:
        unexpected.append(f'part1 stored {name}')
    if same_stderr != expect_stderr:
        unexpected.append(f'part1 stderr {name}')
    if b.tmp_marker and not opts.get('plant_marker'):
        unexpected.append(f'part1 head marker {name}')

print('Part 2: dead stderr reader, stderr-robustness cases')
for name, fn in s.CASES.items():
    args, opts, _ = fn()
    a, b = s.Run(base, args, dead_stderr=True, **opts), s.Run(new, args, dead_stderr=True, **opts)
    ok = stored(b) == live_head[name]
    print(f'  {name}: base rc={a.returncode} archived={len(a.events)} sent={len(a.sent)} | '
          f'head rc={b.returncode} archived={len(b.events)} sent={len(b.sent)} | '
          f'head stored {"= live" if ok else "!= live"}')
    if not ok:
        unexpected.append(f'part2 {name}')

print('Part 3: live stderr, truncation-warning cases')
for name, fn in t.CASES.items():
    argv, env, db, exp = fn()
    closed = exp.get('closed_stderr', False)
    a, b = t.Run(base, argv, env, db, closed), t.Run(new, argv, env, db, closed)
    va = dict(rc=a.returncode, stdout=a.stdout, stderr=a.stderr, events=[strip(e) for e in a.events],
              sent=[strip(e) for e in a.sent], log=unclock(a.log))
    vb = dict(rc=b.returncode, stdout=b.stdout, stderr=b.stderr, events=[strip(e) for e in b.events],
              sent=[strip(e) for e in b.sent], log=unclock(b.log))
    print(f'  {name}: {"identical" if va == vb else "DIFFERENT"}')
    if va != vb:
        unexpected.append(f'part3 {name}')

print(f'unexpected differences: {len(unexpected)}' + (f' ({", ".join(unexpected)})' if unexpected else ''))
sys.exit(1 if unexpected else 0)

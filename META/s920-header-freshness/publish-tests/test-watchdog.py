import importlib.util, json, os, subprocess, sys, tempfile, time
from pathlib import Path
spec = importlib.util.spec_from_file_location('wd', os.environ.get('WATCHDOG_SCRIPT', '/home/mischa/projects/PhysProof/scripts/freshness-watchdog.py'))
wd = importlib.util.module_from_spec(spec); spec.loader.exec_module(wd)
T = Path(tempfile.mkdtemp(dir=os.environ.get('TMPDIR')))
env = dict(os.environ, GIT_AUTHOR_NAME='t', GIT_AUTHOR_EMAIL='t@t', GIT_COMMITTER_NAME='t', GIT_COMMITTER_EMAIL='t@t')
(T / 'PhysProof').mkdir(); (T / 'PhysProof/A.lean').write_text('a')
for c in (['git', 'init', '-q', '-b', 'main'], ['git', 'config', 'core.hooksPath', '/dev/null'], ['git', 'add', '-A'], ['git', 'commit', '-qm', 'i']):
    subprocess.run(c, cwd=T, env=env, check=True)
tree = subprocess.run(['git', 'rev-parse', 'HEAD:PhysProof'], cwd=T, capture_output=True, text=True).stdout.strip()
wd.PROJECT_ROOT = T
R, V = T / '.dashboard-last-sync.json', T / '.dashboard-freshness.json'
def iso(age): return time.strftime('%Y-%m-%dT%H:%M:%S.000Z', time.gmtime(time.time() - age))
def rec(nonce='n1', tree_=tree, age=60): R.write_text(json.dumps({'nonce': nonce, 'response_timestamp': iso(age), 'git_hash': 'abc', 'physproof_tree': tree_}))
def verdict(code, nonce='n1', rows=None):
    V.write_text(json.dumps({'exit_code': code, 'rows': rows or [], 'shipped_record': {'nonce': nonce} if nonce else None}))
    t = time.time() + 1; os.utime(V, (t, t))
ok = fail = 0
def case(name, want):
    global ok, fail
    got = wd.check_dashboard_sync()
    good = got[0] == want
    ok += good; fail += not good
    print(('ok   ' if good else 'FAIL ') + f'{name}: {got[0]} - {got[1]}')
for p in (R, V): p.unlink(missing_ok=True)
case('no record', 'YELLOW')
R.write_text('{bad'); case('record unreadable', 'RED')
rec(); case('record, no verdict', 'YELLOW')
rec(); verdict(0); case('verified this publish (exit 0, same nonce)', 'GREEN')
rec(); verdict(1, rows=[{'stat': 'rigor', 'verdict': 'STALE'}]); case('this publish STALE (exit 1)', 'RED')
rec(); verdict(2); case('this publish instrument failure (exit 2)', 'RED')
rec(); verdict(3); case('this publish inconclusive (exit 3)', 'YELLOW')
rec(nonce='n2'); verdict(1, nonce='n1'); case('failed verdict about an EARLIER publish', 'YELLOW')
rec(nonce='n2'); verdict(0, nonce='n1'); case('OK verdict about an earlier publish', 'YELLOW')
rec(tree_='0' * 40); verdict(0); case('shipped tree != HEAD:PhysProof', 'YELLOW')
rec(age=7 * 3600); verdict(0); case('last sync 7 h old', 'YELLOW')
rec(); V.write_text('nope'); case('verdict unreadable', 'RED')
rec(); V.write_text(json.dumps({'rows': [{'stat': 'x', 'verdict': 'FIDELITY'}]})); os.utime(V, (time.time() + 1,) * 2); case('no exit_code, a FIDELITY row, newer file', 'RED')
# --- autosync backstop (review D10) ---
P, L = T / '.dashboard-sync.pending', T / '.dashboard-autosync.lock'
def case3(name, want_status, want_repair):
    global ok, fail
    got = wd.check_dashboard_sync()
    good = got[0] == want_status and got[2] == want_repair
    ok += good; fail += not good
    print(('ok   ' if good else 'FAIL ') + f'{name}: {got[0]} repair={got[2]} - {got[1]}')
rec(); verdict(0)
case3('verified, no pending mark', 'GREEN', None)
P.write_text('x: y\n'); L.write_text('0\n')
case3('verified + abandoned pending mark (no waiter)', 'YELLOW', 'autosync-wait')
holder = subprocess.Popen(['bash', '-c', f'exec 7<>"{L}"; flock 7; sleep 30'])
time.sleep(0.5)
case3('pending mark held by a waiter', 'GREEN', None)
holder.kill(); holder.wait()
(T / '.dashboard-autosync.disabled').write_text('x')
case3('pending mark, autosync paused', 'YELLOW', None)
(T / '.dashboard-autosync.disabled').unlink()
rec(); verdict(1, rows=[{'stat': 'rigor', 'verdict': 'STALE'}])
case3('RED verdict + abandoned pending: stays RED, asks for the waiter', 'RED', 'autosync-wait')
# the repair starts `dashboard-autosync.sh --wait --reason watchdog-backstop`, detached, fds closed
(T / 'scripts').mkdir(exist_ok=True)
(T / 'scripts/dashboard-autosync.sh').write_text('#!/bin/bash\nexec 7<>.dashboard-autosync.lock\necho "$@ fd9=$( [ -e /proc/$$/fd/9 ] && echo open || echo closed ) cwd=$PWD" > waiter.args\nsleep 3\n')
fd9 = os.open(str(T / 'caller.lock'), os.O_WRONLY | os.O_CREAT); os.dup2(fd9, 9)
t0 = time.time(); r = wd.run_repair('dashboard_sync', 'autosync-wait'); el = time.time() - t0
os.close(9)
args = ''
for _ in range(30):
    if (T / 'waiter.args').exists() and (T / 'waiter.args').read_text().strip():
        args = (T / 'waiter.args').read_text().strip(); break
    time.sleep(0.1)
good = r is True and args.startswith('--wait --reason watchdog-backstop fd9=closed') and f'cwd={T}' in args and el < 3
ok += good; fail += not good
print(('ok   ' if good else 'FAIL ') + f'repair autosync-wait starts the waiter detached ({el:.2f}s): {args}')
P.unlink()
print(f'watchdog L5: {ok} passed, {fail} failed'); sys.exit(1 if fail else 0)

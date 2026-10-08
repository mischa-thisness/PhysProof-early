#!/usr/bin/env python3
"""Guard, trigger, pacing and wiring tests for scripts/dashboard-autosync.sh.

Every case runs in a throwaway git repo holding a COPY of the script and of
the three hooks, plus a stub scripts/push-dashboard.sh that only appends its
environment to a file. Cases run with --dry-run / PHYSPROOF_AUTOSYNC_DRY_RUN=1
except the one that proves the real invocation path, which reaches the stub.
Run it under bwrap --unshare-net with the real tree read-only: nothing can
POST and nothing can write the real checkout.
"""
import json, os, shutil, subprocess, sys, tempfile, time
from pathlib import Path

REAL = Path('/home/mischa/projects/PhysProof')
SCRIPT = Path(os.environ.get('AUTOSYNC_SCRIPT', str(REAL / 'scripts/dashboard-autosync.sh')))
HOOKS = ['post-commit', 'post-merge', 'post-rewrite']
STUB = '''#!/bin/bash
printf '%s SKIP_BUILD=%s SKIP_BRIDGE=%s SKIP_JOURNALS=%s fd7=%s ARR=%s DPO=%s DRNO=%s PLW=%s RDS=%s\\n' "$(date +%s)" "${SKIP_BUILD:-}" "${SKIP_BRIDGE:-}" "${SKIP_JOURNALS:-}" "$( [ -e /proc/$$/fd/7 ] && echo open || echo closed )" "${ALLOW_REVISION_REGRESS-unset}" "${DASHBOARD_PAYLOAD_OUT-unset}" "${DASHBOARD_RECORD_NONCE_OUT-unset}" "${PUBLISH_LOCK_WAIT-unset}" "${REQUIRE_DASHBOARD_SYNC-unset}" >> "$(dirname "$0")/../stub-push.calls"
if [ -n "${STUB_WRITE_RECORD:-}" ]; then
  printf '{"nonce":"%s","physproof_tree":"%s"}' "n$RANDOM$RANDOM" "$(git rev-parse HEAD:PhysProof)" > .dashboard-last-sync.json
fi
exit "${STUB_RC:-0}"
'''
GIT_ENV = dict(GIT_AUTHOR_NAME='t', GIT_AUTHOR_EMAIL='t@t', GIT_COMMITTER_NAME='t', GIT_COMMITTER_EMAIL='t@t')
results = []


def sh(cmd, cwd, env=None, check=True, timeout=60):
    e = dict(os.environ, **GIT_ENV)
    for k in list(e):
        if k.startswith('PHYSPROOF_AUTOSYNC'):
            del e[k]
    e.update(env or {})
    r = subprocess.run(cmd, cwd=cwd, env=e, capture_output=True, text=True, timeout=timeout,
                       shell=isinstance(cmd, str))
    if check and r.returncode != 0:
        raise RuntimeError(f'{cmd}: rc={r.returncode}\n{r.stdout}\n{r.stderr}')
    return r


def make_repo(base, name, hooks=False, env_file=True):
    root = Path(base) / name
    (root / 'scripts').mkdir(parents=True)
    (root / 'PhysProof').mkdir()
    (root / 'JOURNAL/continuity').mkdir(parents=True)
    shutil.copy(SCRIPT, root / 'scripts/dashboard-autosync.sh')
    (root / 'scripts/push-dashboard.sh').write_text(STUB)
    (root / 'PhysProof/A.lean').write_text('-- a\n')
    (root / 'ROADMAP.md').write_text('# r\n')
    (root / 'heartbeats.md').write_text('# h\n')
    (root / '.gitignore').write_text('.env\n.dashboard-*\nstub-push.calls\n')
    if env_file:
        (root / '.env').write_text('# fixture, no credentials\n')
    sh(['git', 'init', '-q', '-b', 'main'], root)
    if hooks:
        (root / '.githooks').mkdir()
        for h in HOOKS:
            shutil.copy(REAL / '.githooks' / h, root / '.githooks' / h)
        sh(['git', 'config', 'core.hooksPath', '.githooks'], root)
    else:
        sh(['git', 'config', 'core.hooksPath', '/dev/null'], root)
    sh('git add -A && git commit -q -m init', root, env={'PHYSPROOF_AUTOSYNC': '0'})
    return root


def write_record(root, tree=None, age_s=0):
    if tree is None:
        tree = sh(['git', 'rev-parse', 'HEAD:PhysProof'], root).stdout.strip()
    ts = time.time() - age_s
    rec = {'nonce': 'x', 'response_timestamp': time.strftime('%Y-%m-%dT%H:%M:%S.000Z', time.gmtime(ts)),
           'git_hash': 'x', 'physproof_tree': tree, 'tree_fingerprint': 'x', 'synced_at_local': None}
    p = root / '.dashboard-last-sync.json'
    p.write_text(json.dumps(rec))
    os.utime(p, (ts, ts))


def log_text(root):
    p = root / '.dashboard-autosync.log'
    return p.read_text() if p.exists() else ''


def wait_for(pred, timeout=25):
    end = time.time() + timeout
    while time.time() < end:
        if pred():
            return True
        time.sleep(0.25)
    return pred()


def case(name, ok, detail=''):
    results.append((name, bool(ok)))
    print(f"{'ok  ' if ok else 'FAIL'} {name}" + (f'  [{detail}]' if detail and not ok else ''))


FAST = {'PHYSPROOF_AUTOSYNC_DEBOUNCE_S': '1', 'PHYSPROOF_AUTOSYNC_MIN_S': '0'}


def detach(root, env=None, extra=()):
    return sh(['bash', 'scripts/dashboard-autosync.sh', '--detach', *extra, '--reason', 'test'], root, env=env)


def no_side_effects(root):
    return not (root / '.dashboard-sync.pending').exists() and not (root / '.dashboard-autosync.log').exists()


def main():
    base = tempfile.mkdtemp(prefix='autosync-', dir=os.environ.get('TMPDIR'))
    try:
        # --- guards: each must leave no pending mark, no waiter, no log ---
        for label, env, prep in [
            ('guard: PHYSPROOF_AUTOSYNC=0', {'PHYSPROOF_AUTOSYNC': '0'}, None),
            ('guard: PHYSPROOF_AUTOSYNC=off', {'PHYSPROOF_AUTOSYNC': 'off'}, None),
            ('guard: .dashboard-autosync.disabled', {}, lambda r: (r / '.dashboard-autosync.disabled').write_text('x')),
            ('guard: branch not main', {}, lambda r: sh(['git', 'checkout', '-q', '-b', 'feature'], r)),
            ('guard: detached HEAD', {}, lambda r: sh(['git', 'checkout', '-q', '--detach'], r)),
            ('guard: no .env', {}, lambda r: (r / '.env').unlink()),
        ]:
            r = make_repo(base, label.split(':')[1].strip().replace(' ', '_').replace('.', '').replace('=', '_'))
            if prep:
                prep(r)
            detach(r, dict(FAST, **env), ['--dry-run'])
            time.sleep(2)
            case(label, no_side_effects(r), log_text(r))

        # linked worktree of an otherwise eligible primary
        prim = make_repo(base, 'primary_for_wt')
        wt = Path(base) / 'linked_wt'
        sh(['git', 'worktree', 'add', '-q', '-b', 'main2', str(wt)], prim)
        sh(['git', 'checkout', '-q', 'main'], prim)
        # make the linked worktree look eligible apart from being linked: on main, with .env
        sh(['git', 'checkout', '-q', '--detach'], prim)
        sh(['git', 'checkout', '-q', 'main'], wt)
        (wt / '.env').write_text('x')
        st = sh(['bash', 'scripts/dashboard-autosync.sh', '--status'], wt).stdout
        detach(wt, FAST, ['--dry-run'])
        time.sleep(2)
        case('guard: linked worktree (on main, .env present)', no_side_effects(wt) and 'not the primary worktree' in st, st)

        # --- trigger: matching record -> nothing; then each trigger kind ---
        r = make_repo(base, 'trigger')
        write_record(r)
        st = sh(['bash', 'scripts/dashboard-autosync.sh', '--status'], r).stdout
        detach(r, FAST, ['--dry-run'])
        time.sleep(2)
        case('trigger: record matches HEAD:PhysProof -> no sync', no_side_effects(r) and 'trigger:  none' in st, st)
        for label, act in [
            ('trigger: HEAD:PhysProof moved', lambda: sh("echo b >> PhysProof/A.lean && git commit -qam b", r)),
            ('trigger: new continuity record', lambda: (r / 'JOURNAL/continuity/rec.json').write_text('{}')),
            ('trigger: ROADMAP.md changed', lambda: (r / 'ROADMAP.md').write_text('# r2\n')),
            ('trigger: heartbeats.md changed', lambda: (r / 'heartbeats.md').write_text('# h2\n')),
        ]:
            write_record(r, age_s=5)
            for f in ('.dashboard-autosync.log', '.dashboard-sync.pending', '.dashboard-autosync.lock'):
                (r / f).unlink(missing_ok=True)
            time.sleep(1.1)
            act()
            st = sh(['bash', 'scripts/dashboard-autosync.sh', '--status'], r).stdout
            detach(r, FAST, ['--dry-run'])
            got = wait_for(lambda: 'DRY RUN: would run' in log_text(r) and 'waiter done' in log_text(r))
            calls = (r / 'stub-push.calls').exists()
            case(label, 'trigger:  due' in st and got and not calls and not (r / '.dashboard-sync.pending').exists(),
                 st + log_text(r))

        # --- no record yet on this seat -> due; dry run never calls push ---
        r = make_repo(base, 'norecord')
        detach(r, FAST, ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('trigger: no publish record yet -> dry-run sync, push not called',
             got and 'DRY RUN: would run' in log_text(r) and not (r / 'stub-push.calls').exists(), log_text(r))

        # env form of dry run
        r = make_repo(base, 'envdry')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_DRY_RUN='1'))
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('dry run via PHYSPROOF_AUTOSYNC_DRY_RUN=1', got and 'DRY RUN: would run' in log_text(r)
             and not (r / 'stub-push.calls').exists(), log_text(r))

        # --- debounce: the sync waits DEBOUNCE_S after the latest trigger ---
        r = make_repo(base, 'debounce')
        t0 = time.time()
        detach(r, {'PHYSPROOF_AUTOSYNC_DEBOUNCE_S': '4', 'PHYSPROOF_AUTOSYNC_MIN_S': '0'}, ['--dry-run'])
        got = wait_for(lambda: 'DRY RUN: would run' in log_text(r), timeout=30)
        el = time.time() - t0
        case('pacing: 4 s debounce honoured', got and el >= 3.5, f'elapsed {el:.1f}s')

        # --- min interval: a sync 10 s ago and MIN_S=600 -> no sync within 6 s ---
        r = make_repo(base, 'mininterval')
        write_record(r, tree='0' * 40, age_s=10)
        detach(r, {'PHYSPROOF_AUTOSYNC_DEBOUNCE_S': '0', 'PHYSPROOF_AUTOSYNC_MIN_S': '600'}, ['--dry-run'])
        time.sleep(6)
        lt = log_text(r)
        case('pacing: 600 s minimum interval holds the sync', 'waiter started' in lt and 'DRY RUN: would run' not in lt
             and (r / '.dashboard-sync.pending').exists(), lt)
        sh("pkill -f 'mininterval/scripts/dashboard-autosync.sh' || true", r, check=False)

        # --- busy: a process holding .lake-build.lock open delays, then gives up with the mark kept ---
        for lockname in ('.lake-build.lock', '.session-loop.lock', '.dashboard-publish.lock'):
            r = make_repo(base, 'busy' + lockname.replace('.', '_'))
            holder = subprocess.Popen(['bash', '-c', f'exec 3>"{lockname}"; flock 3; sleep 40'], cwd=r)
            time.sleep(0.5)
            detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_MAX_WAIT_S='2', PHYSPROOF_AUTOSYNC_POLL_S='1'), ['--dry-run'])
            got = wait_for(lambda: 'still busy' in log_text(r), timeout=60)
            holder.kill()
            case(f'busy: {lockname} held -> no sync, pending kept', got and 'DRY RUN: would run' not in log_text(r)
                 and (r / '.dashboard-sync.pending').exists(), log_text(r))

        # --- seat guard (review D3): default-on only on the listed seats ---
        r = make_repo(base, 'seat_off')
        st = sh(['bash', 'scripts/dashboard-autosync.sh', '--status'], r, env={'PHYSPROOF_AUTOSYNC_SEATS': 'some-other-host'}).stdout
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_SEATS='some-other-host'), ['--dry-run'])
        time.sleep(2)
        case('guard: seat not in PHYSPROOF_AUTOSYNC_SEATS -> nothing', no_side_effects(r) and 'not enabled on seat' in st, st + log_text(r))
        r = make_repo(base, 'seat_empty')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_SEATS=''), ['--dry-run'])
        time.sleep(2)
        case('guard: empty PHYSPROOF_AUTOSYNC_SEATS -> nothing', no_side_effects(r), log_text(r))
        r = make_repo(base, 'seat_enabled_file')
        (r / '.dashboard-autosync.enabled').write_text('x')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_SEATS='some-other-host'), ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('guard: other seat + .dashboard-autosync.enabled -> syncs (dry run)', got and 'DRY RUN: would run' in log_text(r), log_text(r))
        r = make_repo(base, 'seat_env_on')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_SEATS='some-other-host', PHYSPROOF_AUTOSYNC='1'), ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('guard: other seat + PHYSPROOF_AUTOSYNC=1 -> syncs (dry run)', got and 'DRY RUN: would run' in log_text(r), log_text(r))
        r = make_repo(base, 'seat_disabled_wins')
        (r / '.dashboard-autosync.enabled').write_text('x')
        (r / '.dashboard-autosync.disabled').write_text('x')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC='1'), ['--dry-run'])
        time.sleep(2)
        case('guard: .dashboard-autosync.disabled beats enabled file and =1', no_side_effects(r), log_text(r))
        hn = subprocess.run(['uname', '-n'], capture_output=True, text=True).stdout.strip()
        r = make_repo(base, 'seat_listed')
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_SEATS=f'x {hn} y'), ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('guard: this seat listed among others -> syncs (dry run)', got and 'DRY RUN: would run' in log_text(r), log_text(r))

        # --- lifecycle busy (review D2): this checkout's end-session.sh etc. running ---
        for name in ('end-session.sh', 'superend-session.sh', 'start-session.sh', 'deploy-dashboard.sh', 'refresh-dashboard-metrics.sh'):
            r = make_repo(base, 'life_' + name.split('.')[0].replace('-', '_'))
            (r / 'scripts' / name).write_text('#!/bin/bash\nsleep 40\n')
            holder = subprocess.Popen(['bash', f'scripts/{name}', 'arg'], cwd=r)
            time.sleep(0.5)
            detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_MAX_WAIT_S='2', PHYSPROOF_AUTOSYNC_POLL_S='1'), ['--dry-run'])
            got = wait_for(lambda: 'still busy' in log_text(r), timeout=60)
            holder.kill()
            case(f'busy: {name} running from this checkout -> no sync, pending kept',
                 got and f'{name} is running' in log_text(r) and 'DRY RUN: would run' not in log_text(r)
                 and (r / '.dashboard-sync.pending').exists(), log_text(r))
        # control: the same script running from ANOTHER checkout does not block
        other = make_repo(base, 'life_other_checkout')
        (other / 'scripts/end-session.sh').write_text('#!/bin/bash\nsleep 40\n')
        holder = subprocess.Popen(['bash', 'scripts/end-session.sh'], cwd=other)
        r = make_repo(base, 'life_control')
        time.sleep(0.5)
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_MAX_WAIT_S='5', PHYSPROOF_AUTOSYNC_POLL_S='1'), ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r), timeout=30)
        holder.kill()
        case('busy control: end-session.sh of another checkout does not block', got and 'DRY RUN: would run' in log_text(r), log_text(r))
        # absolute path form, from another cwd, still matched
        r = make_repo(base, 'life_abs')
        (r / 'scripts/end-session.sh').write_text('#!/bin/bash\nsleep 40\n')
        holder = subprocess.Popen(['bash', str(r / 'scripts/end-session.sh')], cwd=base)
        time.sleep(0.5)
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_MAX_WAIT_S='2', PHYSPROOF_AUTOSYNC_POLL_S='1'), ['--dry-run'])
        got = wait_for(lambda: 'still busy' in log_text(r), timeout=60)
        holder.kill()
        case('busy: end-session.sh by absolute path from another cwd -> busy', got and 'end-session.sh is running' in log_text(r), log_text(r))

        # --- log rotation (review D10) ---
        r = make_repo(base, 'logrot')
        (r / '.dashboard-autosync.log').write_text('OLD LINE\n' * 200)
        detach(r, dict(FAST, PHYSPROOF_AUTOSYNC_LOG_MAX='100'), ['--dry-run'])
        got = wait_for(lambda: 'waiter done' in log_text(r))
        old = (r / '.dashboard-autosync.log.1').read_text() if (r / '.dashboard-autosync.log.1').exists() else ''
        case('log: over PHYSPROOF_AUTOSYNC_LOG_MAX -> moved to .log.1 at waiter start',
             got and old.startswith('OLD LINE') and 'OLD LINE' not in log_text(r), log_text(r)[:300])

        # --- coalescing: three quick triggers -> one waiter, one sync ---
        r = make_repo(base, 'coalesce')
        env = {'PHYSPROOF_AUTOSYNC_DEBOUNCE_S': '3', 'PHYSPROOF_AUTOSYNC_MIN_S': '0'}
        for _ in range(3):
            detach(r, env, ['--dry-run'])
            time.sleep(0.3)
        got = wait_for(lambda: 'waiter done' in log_text(r), timeout=40)
        lt = log_text(r)
        time.sleep(7)  # let any late waiter take the lock, find nothing pending and exit
        lt = log_text(r)
        case('coalescing: 3 triggers -> exactly 1 sync (late waiters find nothing pending)',
             lt.count('DRY RUN: would run') == 1 and '3 trigger(s) coalesced' in lt
             and lt.count('sync start') == 1, lt)

        # --- real invocation path reaches the (stub) push with the documented flags, fd 7 closed ---
        r = make_repo(base, 'realpath')
        detach(r, FAST)
        got = wait_for(lambda: 'sync end: push-dashboard.sh exit 0' in log_text(r))
        calls = (r / 'stub-push.calls').read_text() if (r / 'stub-push.calls').exists() else ''
        case('run: stub push called once with SKIP_BUILD/BRIDGE/JOURNALS=1, waiter lock fd closed',
             got and calls.count('\n') == 1 and 'SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 fd7=closed' in calls,
             log_text(r) + calls)

        # --- publish overrides from the committing shell are not inherited (review D6) ---
        r = make_repo(base, 'envscrub')
        detach(r, dict(FAST, ALLOW_REVISION_REGRESS='1', DASHBOARD_PAYLOAD_OUT='/tmp/x.json',
                       DASHBOARD_RECORD_NONCE_OUT='/tmp/n', PUBLISH_LOCK_WAIT='1', REQUIRE_DASHBOARD_SYNC='1'))
        got = wait_for(lambda: 'sync end: push-dashboard.sh exit 0' in log_text(r))
        calls = (r / 'stub-push.calls').read_text() if (r / 'stub-push.calls').exists() else ''
        case('run: ALLOW_REVISION_REGRESS / DASHBOARD_PAYLOAD_OUT / DASHBOARD_RECORD_NONCE_OUT / PUBLISH_LOCK_WAIT / REQUIRE_DASHBOARD_SYNC unset for the push',
             got and 'ARR=unset DPO=unset DRNO=unset PLW=unset RDS=unset' in calls, log_text(r) + calls)

        # --- failing push: retried, gives up after 3, pending kept ---
        r = make_repo(base, 'failing')
        detach(r, dict(FAST, STUB_RC='1'))
        got = wait_for(lambda: 'giving up after 3' in log_text(r), timeout=40)
        calls = (r / 'stub-push.calls').read_text().count('\n') if (r / 'stub-push.calls').exists() else 0
        case('run: failing push retried 3x then pending kept', got and calls == 3
             and (r / '.dashboard-sync.pending').exists(), log_text(r))

        # --- shipped but the post-publish check failed: no retry (P7 exit 1) ---
        r = make_repo(base, 'shippedfail')
        detach(r, dict(FAST, STUB_RC='1', STUB_WRITE_RECORD='1'))
        got = wait_for(lambda: 'waiter done' in log_text(r) or 'not retrying' in log_text(r), timeout=40)
        time.sleep(2)
        calls = (r / 'stub-push.calls').read_text().count('\n') if (r / 'stub-push.calls').exists() else 0
        case('run: published-but-unverified push (exit 1, new record) is not retried', got and calls == 1
             and 'not retrying' in log_text(r) and not (r / '.dashboard-sync.pending').exists(), log_text(r))

        # --- hooks: commit, merge, amend each ask the autosync ---
        r = make_repo(base, 'hooks', hooks=True)
        write_record(r)  # nothing due yet
        hook_env = dict(FAST, PHYSPROOF_AUTOSYNC_DRY_RUN='1')
        # post-commit
        for f in ('.dashboard-autosync.log',):
            (r / f).unlink(missing_ok=True)
        sh("echo c >> PhysProof/A.lean && git commit -qam c", r, env=hook_env)
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('hook: post-commit -> autosync (dry run)', got and 'waiter started (post-commit), DRY RUN' in log_text(r) and 'DRY RUN: would run' in log_text(r), log_text(r))
        # post-merge: a fast-forward pull/merge moves the tree without a commit
        write_record(r)
        (r / '.dashboard-autosync.log').unlink(missing_ok=True)
        sh(['git', '-c', 'core.hooksPath=/dev/null', 'checkout', '-q', '-b', 'topic'], r)
        sh("echo m >> PhysProof/A.lean && git -c core.hooksPath=/dev/null commit -qam m", r)
        sh(['git', '-c', 'core.hooksPath=/dev/null', 'checkout', '-q', 'main'], r)
        sh(['git', 'merge', '-q', '--ff-only', 'topic'], r, env=hook_env)
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('hook: post-merge (fast-forward) -> autosync (dry run)', got and 'waiter started (post-merge), DRY RUN' in log_text(r) and 'DRY RUN: would run' in log_text(r), log_text(r))
        # post-rewrite: amend
        write_record(r)
        (r / '.dashboard-autosync.log').unlink(missing_ok=True)
        time.sleep(1.1)
        (r / 'PhysProof/A.lean').write_text('-- amended\n')
        sh(['git', '-c', 'core.hooksPath=.githooks', 'commit', '-q', '-a', '--amend', '--no-edit'], r, env=hook_env)
        got = wait_for(lambda: log_text(r).count('waiter done') >= 2)
        lt = log_text(r)
        case('hook: post-rewrite (amend) -> autosync (dry run)', got and 'waiter started (post-rewrite amend), DRY RUN' in lt and lt.count('DRY RUN: would run') == 1, lt)
        # post-rewrite on its own (an amend also fires post-commit, which could mask it)
        write_record(r, tree='0' * 40)
        (r / '.dashboard-autosync.log').unlink(missing_ok=True)
        sh("printf 'a b\\n' | bash .githooks/post-rewrite rebase", r, env=hook_env)
        got = wait_for(lambda: 'waiter done' in log_text(r))
        case('hook: post-rewrite alone (rebase) -> autosync (dry run)', got and 'waiter started (post-rewrite rebase), DRY RUN' in log_text(r) and 'DRY RUN: would run' in log_text(r), log_text(r))
        case('hooks never called the push (dry run)', not (r / 'stub-push.calls').exists())
        # hook in a linked worktree does nothing
        wt = Path(base) / 'hooks_wt'
        sh(['git', '-c', 'core.hooksPath=/dev/null', 'worktree', 'add', '-q', '-b', 'wtb', str(wt)], r)
        (wt / '.env').write_text('x')
        sh("echo w >> PhysProof/A.lean && git commit -qam w", wt, env=hook_env)
        time.sleep(2)
        case('hook: commit in a linked worktree -> nothing', no_side_effects(wt))
        # a commit must not wait for the debounce: post-commit returns at once
        write_record(r)
        t0 = time.time()
        sh("echo q >> PhysProof/A.lean && git commit -qam q", r, env={'PHYSPROOF_AUTOSYNC_DEBOUNCE_S': '30', 'PHYSPROOF_AUTOSYNC_DRY_RUN': '1'})
        el = time.time() - t0
        case('hook: commit returns without waiting (<3 s with a 30 s debounce)', el < 3, f'{el:.2f}s')
        sh("pkill -f 'hooks/scripts/dashboard-autosync.sh' || true", r, check=False)
    finally:
        time.sleep(0.5)
        shutil.rmtree(base, ignore_errors=True)
    n_ok = sum(1 for _, ok in results if ok)
    print(f'autosync: {n_ok} passed, {len(results) - n_ok} failed')
    return 0 if n_ok == len(results) else 1


if __name__ == '__main__':
    sys.exit(main())

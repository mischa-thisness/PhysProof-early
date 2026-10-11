#!/usr/bin/env python3
"""
freshness-watchdog.py — Detect and repair staleness across PhysProof infrastructure.

Checks age of strategy index, contagion DB, activity log size, daemon health,
template drift, and dashboard sync. Auto-repairs simple cases.

Usage:
  python3 scripts/freshness-watchdog.py              # full report
  python3 scripts/freshness-watchdog.py --repair      # auto-fix what's stale
  python3 scripts/freshness-watchdog.py --summary     # one-line for briefing
  python3 scripts/freshness-watchdog.py --json        # machine-readable
"""

import argparse
import fcntl
import json
import os
import re
import signal
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _tree_identity import behind_reason as _source_behind  # noqa: E402

# Components to check
CHECKS = [
    'strategy_index',
    'contagion_db',
    'activity_log',
    'daemon_sysmetrics',
    'daemon_inverter',
    'dashboard_sync',
    'sorry_db',
    'compliance_db',
]


def check_file_age(path, max_age_hours=24):
    """Check if a file is stale. Returns (status, age_hours, detail)."""
    if not path.is_file():
        return 'RED', None, f"File missing: {path.name}"
    age_s = time.time() - path.stat().st_mtime
    age_h = age_s / 3600
    if age_h > max_age_hours:
        return 'YELLOW', round(age_h, 1), f"{path.name} is {age_h:.1f}h old (max {max_age_hours}h)"
    return 'GREEN', round(age_h, 1), f"{path.name} is {age_h:.1f}h old"


def check_strategy_index():
    """Check .strategy-index.json freshness vs latest journal."""
    idx_path = PROJECT_ROOT / '.strategy-index.json'
    journal_dir = PROJECT_ROOT / 'JOURNAL'

    if not idx_path.is_file():
        return 'RED', 'Strategy index missing', 'rebuild'

    journals = sorted(journal_dir.glob('session-*.md'), key=lambda p: p.stat().st_mtime)
    if not journals:
        return 'GREEN', 'Strategy index OK (no journals to compare)', None

    idx_mtime = idx_path.stat().st_mtime
    latest_journal_mtime = journals[-1].stat().st_mtime

    if idx_mtime < latest_journal_mtime:
        age_diff = (latest_journal_mtime - idx_mtime) / 3600
        return 'YELLOW', f'Strategy index is {age_diff:.1f}h older than latest journal', 'rebuild'

    return 'GREEN', 'Strategy index is current', None


def check_contagion_db():
    """Check .contagion-db freshness vs latest .lean file."""
    db_path = PROJECT_ROOT / '.contagion-db'
    lean_dir = PROJECT_ROOT / 'PhysProof'

    if not db_path.is_file():
        return 'RED', 'Contagion DB missing', 'rebuild'

    db_mtime = db_path.stat().st_mtime

    # Find newest .lean file
    newest_lean = 0
    for root, _, files in os.walk(lean_dir):
        for f in files:
            if f.endswith('.lean'):
                mt = os.path.getmtime(os.path.join(root, f))
                newest_lean = max(newest_lean, mt)

    if newest_lean > 0 and db_mtime < newest_lean:
        age_diff = (newest_lean - db_mtime) / 3600
        return 'YELLOW', f'Contagion DB is {age_diff:.1f}h older than latest .lean edit', 'rebuild'

    return 'GREEN', 'Contagion DB is current', None


def check_activity_log():
    """Check activity.log size."""
    log_path = PROJECT_ROOT / 'JOURNAL' / 'activity.log'

    if not log_path.is_file():
        return 'GREEN', 'No activity.log yet', None

    line_count = sum(1 for _ in open(log_path))
    size_kb = log_path.stat().st_size / 1024

    if line_count > 15000:
        return 'RED', f'Activity log is {line_count} lines ({size_kb:.0f}KB) -- needs archival', 'archive'
    elif line_count > 10000:
        return 'YELLOW', f'Activity log is {line_count} lines ({size_kb:.0f}KB) -- consider archiving', 'archive'

    return 'GREEN', f'Activity log is {line_count} lines ({size_kb:.0f}KB)', None


def check_daemon(name, pid_file_name):
    """Check if a daemon is running via PID file."""
    pid_path = PROJECT_ROOT / pid_file_name
    registry_path = PROJECT_ROOT / '.daemon-registry.json'

    # Try registry first
    if registry_path.is_file():
        try:
            registry = json.loads(registry_path.read_text())
            daemon_info = registry.get('daemons', {}).get(name)
            if daemon_info:
                pid = daemon_info.get('pid')
                heartbeat = daemon_info.get('heartbeat', 0)
                interval = daemon_info.get('interval', 60)
                stale_threshold = interval * 3  # 3x interval = stale

                if pid and _pid_alive(pid):
                    age = time.time() - heartbeat
                    if age > stale_threshold:
                        return 'YELLOW', f'{name} daemon running (PID {pid}) but heartbeat stale ({age:.0f}s)', 'restart'
                    return 'GREEN', f'{name} daemon running (PID {pid}), heartbeat {age:.0f}s ago', None
                else:
                    return 'RED', f'{name} daemon not running (PID {pid} dead)', 'restart'
        except Exception:
            pass

    # Fallback to PID file
    if not pid_path.is_file():
        return 'RED', f'{name} daemon not running (no PID file)', 'restart'

    try:
        pid = int(pid_path.read_text().strip())
    except (ValueError, OSError):
        return 'RED', f'{name} daemon PID file corrupt', 'restart'

    if not _pid_alive(pid):
        return 'RED', f'{name} daemon not running (PID {pid} dead, stale PID file)', 'restart'

    return 'GREEN', f'{name} daemon running (PID {pid})', None


def _pid_alive(pid):
    """Check if a PID is alive."""
    try:
        os.kill(pid, 0)
        return True
    except (ProcessLookupError, PermissionError):
        return False
    except Exception:
        return False


def _parse_iso(value):
    """ISO-8601 string -> POSIX seconds, or None."""
    if not isinstance(value, str) or not value.strip():
        return None
    try:
        from datetime import timezone
        parsed = datetime.fromisoformat(value.strip().replace('Z', '+00:00'))
        if parsed.tzinfo is None:
            parsed = parsed.replace(tzinfo=timezone.utc)
        return parsed.timestamp()
    except ValueError:
        return None


def _freshness_failed(report):
    """(failed, inconclusive, detail) from .dashboard-freshness.json.

    Tolerant of the checker's layout: an explicit exit code wins, then an
    overall verdict/ok field, then per-row verdicts.
    """
    code = report.get('exit_code', report.get('exit'))
    if isinstance(code, int) and not isinstance(code, bool):
        if code in (1, 2):
            return True, False, f'exit {code}'
        if code == 3:
            return False, True, 'exit 3'
        if code == 0:
            return False, False, 'exit 0'
    overall = str(report.get('verdict') or report.get('overall') or '').upper()
    if report.get('ok') is False or overall.split(' ')[0] in (
            'FAIL', 'FAILED', 'STALE', 'FIDELITY', 'REGRESSED', 'INSTRUMENT'):
        return True, False, overall.lower() or 'not ok'
    rows = report.get('rows') or report.get('stats') or report.get('results') or []
    if isinstance(rows, dict):
        rows = [dict(v, stat=k) if isinstance(v, dict) else {'stat': k, 'verdict': v}
                for k, v in rows.items()]
    bad, inconclusive = [], False
    for row in rows if isinstance(rows, list) else []:
        if not isinstance(row, dict):
            continue
        verdict = str(row.get('verdict', '')).upper().split(' ')[0]
        if verdict in ('STALE', 'FIDELITY', 'REGRESSED'):
            bad.append(str(row.get('stat') or row.get('name') or '?'))
        elif verdict == 'INCONCLUSIVE':
            inconclusive = True
    if bad:
        return True, False, 'failing: ' + ', '.join(bad[:6])
    return False, inconclusive, 'rows ok'


def _file_open_by_any(path):
    """True when some process has PATH open, False when none, None when this
    system cannot tell (no /proc). Takes no lock."""
    if not os.path.isdir('/proc/self/fd'):
        return None
    target = os.path.realpath(path)
    me = str(os.getpid())
    for pid in os.listdir('/proc'):
        if not pid.isdigit() or pid == me:
            continue
        try:
            fds = os.listdir(f'/proc/{pid}/fd')
        except OSError:
            continue
        for fd in fds:
            try:
                if os.readlink(f'/proc/{pid}/fd/{fd}') == target:
                    return True
            except OSError:
                continue
    return False


def _autosync_pending():
    """(detail, repair) for an autosync pending mark that no waiter holds.

    scripts/dashboard-autosync.sh leaves .dashboard-sync.pending when its
    waiter gives up (busy for PHYSPROOF_AUTOSYNC_MAX_WAIT_S, or three failed
    pushes in a row). Until the next commit nothing retried it; this is the
    backstop: --repair starts a --wait waiter, which re-checks the guards, the
    trigger and the pacing itself. None when there is no mark or a waiter
    holds .dashboard-autosync.lock.
    """
    pending = PROJECT_ROOT / '.dashboard-sync.pending'
    if not pending.is_file():
        return None
    age_min = max(0.0, (time.time() - pending.stat().st_mtime) / 60)
    if (PROJECT_ROOT / '.dashboard-autosync.disabled').exists():
        return (f'an autosync publish has been pending {age_min:.0f} min, '
                'but autosync is paused (.dashboard-autosync.disabled)'), None
    if _file_open_by_any(PROJECT_ROOT / '.dashboard-autosync.lock'):
        return None
    return (f'an autosync publish has been pending {age_min:.0f} min with no waiter '
            '(gave up busy or after failed pushes; see .dashboard-autosync.log)'), 'autosync-wait'


def check_dashboard_sync():
    """Dashboard publish verdict (below) plus the autosync backstop: an
    abandoned pending mark turns GREEN into YELLOW and asks for the
    'autosync-wait' repair."""
    status, detail, repair = _check_dashboard_publish()
    pending = _autosync_pending()
    if pending:
        pending_detail, pending_repair = pending
        if status == 'GREEN':
            status = 'YELLOW'
        detail = f'{detail}; {pending_detail}'
        repair = repair or pending_repair
    return status, detail, repair


def _check_dashboard_publish():
    """Check the last dashboard publish and its verification (s920 L5).

    Reads the publish record push-dashboard.sh writes after HTTP 200
    (.dashboard-last-sync.json) and the post-publish freshness verdict
    (.dashboard-freshness.json). It used to read .emit-stats-done, a telemetry
    stamp the metrics daemon refreshes every minute, so it printed "synced
    0.0h ago" against a 25.7-minute-old sync and could never fire while the
    daemon ran (verify-publish-paths L7).

    RED     the freshness verdict for the publish now on record failed
            (FIDELITY / STALE / REGRESSED or an instrument failure);
    YELLOW  no record, the last sync's Lean source (the HEAD:PhysProof tree
            or the PhysProof.lean blob, scripts/_tree_identity.py) differs
            from HEAD's, the last sync is more than 6 h old, or the last
            sync has no verdict / an inconclusive one;
    GREEN   otherwise.
    """
    record_path = PROJECT_ROOT / '.dashboard-last-sync.json'
    verdict_path = PROJECT_ROOT / '.dashboard-freshness.json'
    if not record_path.is_file():
        return 'YELLOW', 'No dashboard publish record (.dashboard-last-sync.json) on this seat', None
    try:
        record = json.loads(record_path.read_text())
    except (OSError, ValueError) as exc:
        return 'RED', f'Dashboard publish record unreadable: {exc}', None

    synced = (_parse_iso(record.get('response_timestamp'))
              or _parse_iso(record.get('synced_at_local'))
              or record_path.stat().st_mtime)
    age_h = max(0.0, (time.time() - synced) / 3600)
    when = f'{age_h:.1f}h ago'

    verdict_note = 'not verified by the freshness check'
    inconclusive = False
    if verdict_path.is_file():
        try:
            report = json.loads(verdict_path.read_text())
        except (OSError, ValueError) as exc:
            return 'RED', f'Dashboard freshness verdict unreadable: {exc}', None
        if not isinstance(report, dict):
            return 'RED', 'Dashboard freshness verdict is not a JSON object', None
        failed, inconclusive, detail = _freshness_failed(report)
        # A verdict about an earlier publish says nothing about this one, in
        # either direction. check-dashboard-freshness.py records the publish
        # it judged under shipped_record (the .dashboard-last-sync.json it
        # read); without a nonce, fall back to file order.
        report_nonce = None
        for holder in (report, report.get('shipped_record'), report.get('publish')):
            if isinstance(holder, dict) and isinstance(holder.get('nonce'), str) and holder['nonce']:
                report_nonce = holder['nonce']
                break
        if report_nonce:
            verified_this_sync = report_nonce == record.get('nonce')
        else:
            verified_this_sync = verdict_path.stat().st_mtime >= record_path.stat().st_mtime
        if failed and verified_this_sync:
            return 'RED', (f'Dashboard freshness check FAILED ({detail}); last sync {when}. '
                           'See .dashboard-freshness.json; run make dashboard-freshness'), None
        if failed:
            verdict_note = f'not verified (the last freshness check failed, {detail}, but it judged an earlier publish)'
        elif verified_this_sync:
            verdict_note = 'inconclusive' if inconclusive else 'verified'

    # HEAD:PhysProof and HEAD:PhysProof.lean against what the record shipped,
    # judged by scripts/_tree_identity.py (shared with push-dashboard.sh and
    # dashboard-autosync.sh). The tree object alone does not cover the root
    # module, so a commit that only changed its imports read as not behind.
    behind = _source_behind(record, PROJECT_ROOT)
    if behind:
        return 'YELLOW', f'Dashboard is behind HEAD: last sync {when}; {behind}', None
    if age_h > 6:
        return 'YELLOW', f'Dashboard last synced {when} ({verdict_note})', None
    if verdict_note == 'inconclusive':
        return 'YELLOW', f'Dashboard synced {when}; the freshness check was inconclusive', None
    if verdict_note != 'verified':
        return 'YELLOW', f'Dashboard synced {when}; {verdict_note}', None
    return 'GREEN', f'Dashboard synced {when}, verified (revision {record.get("git_hash") or "?"})', None


def check_sorry_db():
    """Check .sorry-db freshness."""
    status, age, detail = check_file_age(PROJECT_ROOT / '.sorry-db', max_age_hours=12)
    return status, detail, None


def check_compliance_db():
    """Check .emission-compliance.json existence."""
    path = PROJECT_ROOT / '.emission-compliance.json'
    if not path.is_file():
        return 'YELLOW', 'No emission compliance history yet', None
    return 'GREEN', 'Emission compliance DB exists', None


def _run_fixer(cmd, timeout):
    """Run a repair subprocess; True only on exit 0.

    A fixer that runs but fails (non-zero returncode) used to be reported
    as a completed repair; now the failure and its stderr tail surface.
    """
    try:
        result = subprocess.run(
            cmd, capture_output=True, text=True,
            timeout=timeout, cwd=str(PROJECT_ROOT)
        )
    except Exception as e:
        print(f"    Failed: {e}")
        return False
    if result.returncode != 0:
        tail = (result.stderr or result.stdout or '').strip().splitlines()[-3:]
        detail = f" — {' | '.join(tail)}" if tail else ""
        print(f"    Failed: exit {result.returncode}{detail}")
        return False
    return True


def run_repair(check_name, repair_action):
    """Execute auto-repair for a check."""
    if repair_action == 'rebuild' and check_name == 'strategy_index':
        print(f"  Repairing: rebuilding strategy index...")
        return _run_fixer(
            ['python3', 'scripts/strategy-index.py', '--rebuild'], timeout=60)

    elif repair_action == 'rebuild' and check_name == 'contagion_db':
        print(f"  Repairing: rebuilding contagion DB...")
        return _run_fixer(
            ['python3', 'scripts/axiom-contagion.py'], timeout=120)

    elif repair_action == 'restart':
        print(f"  Repairing: restarting daemons...")
        # timeout must exceed start-daemons.sh's own `flock -w 30` — at 30 the
        # subprocess timeout could SIGKILL it between killing the old daemon
        # and starting the new one, leaving ZERO daemons (2026-08-06 audit).
        return _run_fixer(
            ['bash', 'scripts/start-daemons.sh'], timeout=75)

    elif repair_action == 'archive':
        print(f"  Repairing: archiving activity log...")
        log_path = PROJECT_ROOT / 'JOURNAL' / 'activity.log'
        archive_path = PROJECT_ROOT / 'JOURNAL' / f'activity-{datetime.now().strftime("%Y%m%d")}.log.bak'
        lock_path = PROJECT_ROOT / '.activity-log.lock'
        try:
            # Serialize against concurrent appenders: emit.sh (and the
            # ~60s daemons that call it) append under the same
            # .activity-log.lock sidecar that rotate-activity-log.sh uses.
            # Without the lock, any line appended between read and rewrite
            # is silently dropped.
            with open(lock_path, 'a') as lock_f:
                acquired = False
                for _ in range(10):
                    try:
                        fcntl.flock(lock_f, fcntl.LOCK_EX | fcntl.LOCK_NB)
                        acquired = True
                        break
                    except OSError:
                        time.sleep(1)
                if not acquired:
                    print("    Skipped: .activity-log.lock busy >10s "
                          "— log left unarchived")
                    return False
                # Keep last 2000 lines, archive the rest
                lines = log_path.read_text().splitlines()
                if len(lines) > 2000:
                    archive_lines = lines[:-2000]
                    keep_lines = lines[-2000:]
                    # APPEND, never overwrite: a second same-day archival
                    # must not destroy the first run's archived lines
                    # (they were already removed from the live log).
                    with open(archive_path, 'a') as af:
                        af.write('\n'.join(archive_lines) + '\n')
                    # Atomic replace of the live log — no torn write.
                    tmp_path = log_path.with_name(log_path.name + '.tmp')
                    tmp_path.write_text('\n'.join(keep_lines) + '\n')
                    os.replace(tmp_path, log_path)
                    print(f"    Archived {len(archive_lines)} lines to {archive_path.name}")
                    return True
        except Exception as e:
            print(f"    Failed: {e}")
            return False

    elif repair_action == 'autosync-wait' and check_name == 'dashboard_sync':
        print("  Repairing: starting the dashboard autosync waiter for the pending publish...")
        script = PROJECT_ROOT / 'scripts' / 'dashboard-autosync.sh'
        if not script.is_file():
            print("    Failed: scripts/dashboard-autosync.sh is missing")
            return False
        # Detached, every inherited descriptor closed (a waiter that kept a
        # caller's lock fd would pin it), repository-locating GIT_* dropped.
        env = {k: v for k, v in os.environ.items()
               if not k.startswith('GIT_')}
        try:
            with open(os.devnull, 'rb') as devnull, \
                    open(PROJECT_ROOT / '.dashboard-autosync.log', 'ab') as out:
                subprocess.Popen(['bash', str(script), '--wait', '--reason', 'watchdog-backstop'],
                                 cwd=str(PROJECT_ROOT), stdin=devnull, stdout=out, stderr=out,
                                 env=env, close_fds=True, start_new_session=True)
        except OSError as e:
            print(f"    Failed: {e}")
            return False
        # Give the waiter a moment to take its lock, so the re-check sees it.
        for _ in range(20):
            if _file_open_by_any(PROJECT_ROOT / '.dashboard-autosync.lock') is not False:
                break
            time.sleep(0.1)
        return True

    elif repair_action == 'rebuild-analytics':
        print(f"  Repairing: rebuilding analytics DB...")
        return _run_fixer(
            ['python3', 'scripts/emission-analytics.py', '--json'], timeout=120)

    return False


def check_analytics_db():
    """Check .emission-analytics.json is fresh and has real data.

    Flags the pre-session-269 "1 session analyzed" regression if it
    resurfaces: if the stored session_stats has <5 entries despite the
    activity-log corpus covering many sessions, analytics is broken.
    """
    path = PROJECT_ROOT / '.emission-analytics.json'
    if not path.is_file():
        return 'YELLOW', 'Analytics DB missing — run `make analytics`', 'rebuild-analytics'
    try:
        data = json.loads(path.read_text())
    except Exception as exc:
        return 'RED', f'Analytics DB parse failed: {exc}', 'rebuild-analytics'
    stats = data.get('session_stats', [])
    trends = data.get('trends', {})
    sessions = trends.get('sessions_analyzed', 0)
    if sessions <= 1:
        return 'RED', f'Analytics reports only {sessions} session(s) — archive parser broken', 'rebuild-analytics'
    if len(stats) < 5:
        return 'YELLOW', f'Only {len(stats)} session_stats recorded (min 5 expected)', 'rebuild-analytics'
    age_h = (time.time() - path.stat().st_mtime) / 3600
    if age_h > 24:
        return 'YELLOW', f'Analytics DB is {age_h:.1f}h old ({sessions} sessions)', 'rebuild-analytics'
    return 'GREEN', f'Analytics DB current ({sessions} sessions, {len(stats)} recent-stats)', None


def check_retrospective_db():
    """Check .retrospective.json has accumulating session data."""
    path = PROJECT_ROOT / '.retrospective.json'
    if not path.is_file():
        return 'YELLOW', 'Retrospective DB missing', None
    try:
        data = json.loads(path.read_text())
    except Exception:
        return 'RED', 'Retrospective DB parse failed', None
    sessions = data.get('sessions', [])
    if len(sessions) < 3:
        return 'YELLOW', f'Only {len(sessions)} sessions in retrospective (insufficient for trends)', None
    age_h = (time.time() - path.stat().st_mtime) / 3600
    return 'GREEN', f'Retrospective DB has {len(sessions)} sessions (age {age_h:.1f}h)', None


def run_all_checks():
    """Run all freshness checks. Returns list of (name, status, detail, repair)."""
    results = []
    results.append(('strategy_index', *check_strategy_index()))
    results.append(('contagion_db', *check_contagion_db()))
    results.append(('activity_log', *check_activity_log()))
    results.append(('daemon_sysmetrics', *check_daemon('sysmetrics', '.sysmetrics.pid')))
    results.append(('daemon_inverter', *check_daemon('inverter', '.inverter.pid')))
    results.append(('dashboard_sync', *check_dashboard_sync()))
    results.append(('sorry_db', *check_sorry_db()))
    results.append(('compliance_db', *check_compliance_db()))
    results.append(('analytics_db', *check_analytics_db()))
    results.append(('retrospective_db', *check_retrospective_db()))
    return results


def format_report(results):
    """Format freshness report."""
    icons = {'GREEN': '+', 'YELLOW': '~', 'RED': '!'}
    lines = ['  Freshness Report', '  ' + '='*50]

    green = sum(1 for _, s, _, _ in results if s == 'GREEN')
    yellow = sum(1 for _, s, _, _ in results if s == 'YELLOW')
    red = sum(1 for _, s, _, _ in results if s == 'RED')

    lines.append(f'  {green} GREEN | {yellow} YELLOW | {red} RED')
    lines.append('')

    for name, status, detail, repair in results:
        icon = icons.get(status, '?')
        repair_hint = f'  [auto-repair: {repair}]' if repair else ''
        lines.append(f'  [{icon}] {name:25s} {detail}{repair_hint}')

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Freshness watchdog')
    parser.add_argument('--repair', action='store_true', help='Auto-repair stale components')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='Machine-readable output')
    args = parser.parse_args()

    results = run_all_checks()

    if args.summary:
        green = sum(1 for _, s, _, _ in results if s == 'GREEN')
        yellow = sum(1 for _, s, _, _ in results if s == 'YELLOW')
        red = sum(1 for _, s, _, _ in results if s == 'RED')
        status = 'HEALTHY' if red == 0 and yellow <= 1 else ('DEGRADED' if red == 0 else 'UNHEALTHY')
        print(f'  Freshness: {status} ({green}G/{yellow}Y/{red}R)')
        return

    if args.json:
        json_results = [{'name': n, 'status': s, 'detail': d, 'repair': r}
                        for n, s, d, r in results]
        json.dump(json_results, sys.stdout, indent=2)
        print()
        return

    print(format_report(results))

    if args.repair:
        repairs_needed = [(n, r) for n, s, d, r in results if r is not None and s != 'GREEN']
        if not repairs_needed:
            print('\n  No repairs needed.')
        else:
            print(f'\n  Running {len(repairs_needed)} repairs...')
            for name, action in repairs_needed:
                run_repair(name, action)
            # Re-check
            print('\n  Re-checking...')
            results2 = run_all_checks()
            print(format_report(results2))


if __name__ == '__main__':
    main()

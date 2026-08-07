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


def check_dashboard_sync():
    """Check last dashboard sync time."""
    stamp = PROJECT_ROOT / '.emit-stats-done'
    if not stamp.is_file():
        return 'YELLOW', 'No dashboard sync stamp found', None

    age_s = time.time() - stamp.stat().st_mtime
    age_h = age_s / 3600

    if age_h > 6:
        return 'YELLOW', f'Dashboard last synced {age_h:.1f}h ago', None
    return 'GREEN', f'Dashboard synced {age_h:.1f}h ago', None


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

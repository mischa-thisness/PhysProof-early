#!/usr/bin/env bash
# Capture temporal evidence in this checkout. Only dated session_end events
# establish an end time; log mtime and dateless clock prefixes do not.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
python3 - <<'PY'
import json
from datetime import datetime, timezone
from pathlib import Path
import re
import subprocess
import sys

root = Path.cwd()
sys.path.insert(0, str(root / 'scripts'))
from _atomic_json import write_json

now = datetime.now(timezone.utc)
local = now.astimezone()

def parse_timestamp(value):
    try:
        stamp = datetime.fromisoformat(str(value).replace('Z', '+00:00'))
        if stamp.tzinfo is not None and stamp <= now:
            return stamp.astimezone(timezone.utc)
    except (ValueError, TypeError, OverflowError):
        pass
    return None

# Identified events carry UTC dates. Legacy dateless activity lines remain
# unknown unless they include the explicit epoch appended by their producer.
ends = []
activity = root / 'JOURNAL/activity.log'
lines = activity.read_text(errors='replace').splitlines() if activity.is_file() else []
for line in lines:
    if not re.search(r'\]\s+session_end\s*\|', line):
        continue
    stamp = None
    epoch = re.search(r'\bts:(\d{9,})\b', line)
    if epoch:
        try:
            candidate = datetime.fromtimestamp(int(epoch.group(1)), timezone.utc)
            stamp = candidate if candidate <= now else None
        except (ValueError, OverflowError, OSError):
            pass
    if stamp is None:
        prefix = re.match(r'^\[([^]]+)\]', line)
        stamp = parse_timestamp(prefix.group(1)) if prefix else None
    if stamp:
        ends.append((stamp, 'JOURNAL/activity.log:session_end'))

events_root = root / 'JOURNAL/events'
if events_root.is_dir():
    subdirs = [d for d in events_root.iterdir() if d.is_dir()]
    num_dirs = sorted((d for d in subdirs if re.fullmatch(r'\d+', d.name)),
                      key=lambda d: int(d.name), reverse=True)
    other_dirs = [d for d in subdirs if not re.fullmatch(r'\d+', d.name)]
    found_numeric = False
    for d in num_dirs:
        for path in d.glob('*.json'):
            try:
                event = json.loads(path.read_text())
            except (OSError, ValueError):
                continue
            if not isinstance(event, dict) or event.get('type') != 'session_end':
                continue
            stamp = parse_timestamp(event.get('timestamp'))
            if stamp:
                ends.append((stamp, path.relative_to(root).as_posix()))
                found_numeric = True
        if found_numeric:
            break
    for d in other_dirs:
        for path in d.glob('*.json'):
            try:
                event = json.loads(path.read_text())
            except (OSError, ValueError):
                continue
            if not isinstance(event, dict) or event.get('type') != 'session_end':
                continue
            stamp = parse_timestamp(event.get('timestamp'))
            if stamp:
                ends.append((stamp, path.relative_to(root).as_posix()))

last_end, end_source = max(ends) if ends else (None, None)
seconds = (now - last_end).total_seconds() if last_end else None
if seconds is None:
    gap_class = 'unknown'
else:
    gap_class = next((name for upper, name in
                      ((1800, 'active'), (14400, 'warm'), (86400, 'overnight'),
                       (604800, 'multi-day')) if seconds < upper), 'long-gap')

budget_pct = budget_seconds = None
for line in reversed(lines):
    if not re.search(r'\]\s+limits\s*\|', line):
        continue
    match = re.search(r'5h:(\d+)/(\d+)/(\d+)', line)
    if match:
        used, cap, remaining = map(int, match.groups())
        if cap > 0:
            budget_pct, budget_seconds = used * 100 // cap, remaining
        break

session = None
session_path = root / '.session-number'
if session_path.is_file():
    text = session_path.read_text().strip()
    session = int(text) if re.fullmatch(r'[0-9]+', text) else None
else:
    numbers = [int(match.group(1)) for path in (root / 'JOURNAL').glob('session-*.md')
               if (match := re.fullmatch(r'session-(\d+)\.md', path.name))]
    session = max(numbers, default=None)

def commits(since):
    result = subprocess.run(['git', 'log', '--since=' + since, '--format=%H'],
                            capture_output=True, text=True, timeout=15, check=False)
    return len(result.stdout.splitlines()) if result.returncode == 0 else None

state = {
    'version': 1, 'captured_at': now.strftime('%Y-%m-%dT%H:%M:%SZ'),
    'captured_at_human': local.strftime('%Y-%m-%d %H:%M:%S %Z'),
    'date': local.strftime('%Y-%m-%d'), 'day_of_week': local.strftime('%A'),
    'last_session_end': last_end.strftime('%Y-%m-%dT%H:%M:%SZ') if last_end else None,
    'last_session_end_source': end_source,
    'hours_since_last_session': round(seconds / 3600, 2) if seconds is not None else None,
    'gap_class': gap_class, 'budget_used_pct': budget_pct,
    'budget_secs_remaining': budget_seconds, 'session_number': session,
    'commits_24h': commits('24 hours ago'), 'commits_7d': commits('7 days ago'),
}
write_json(root / '.temporal-state.json', state, trailing_newline=True)
if sys.stdout.isatty():
    print('Temporal state captured → .temporal-state.json')
    print('  Now:          ' + state['captured_at_human'])
    print('  Last session: ' + (state['last_session_end'] or 'unknown (no dated session_end evidence)'))
    print('  Session:      ' + str(session if session is not None else 'unknown'))
PY

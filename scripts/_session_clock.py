"""Read-only numbered-session identity and clock from attributed dated events.

Selecting an identity for telemetry never reserves it or authorizes emission.
No journal-name, log-mtime, or harness-transcript fallback establishes a clock.
"""
from __future__ import annotations

from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re

from _session_continuity import validate_event


def session_id(value):
    if isinstance(value, str) and re.fullmatch(r"[1-9][0-9]*", value):
        return value
    return None


def resolve_session(root: Path, selected=None):
    if selected is not None:
        return session_id(selected), "explicit"
    if "PHYSPROOF_SESSION_ID" in os.environ:
        return session_id(os.environ["PHYSPROOF_SESSION_ID"].strip()), "environment"
    try:
        return session_id((root / '.session-number').read_text().strip()), ".session-number"
    except OSError:
        return None, "unknown"


def iso(stamp):
    return stamp.astimezone(timezone.utc).isoformat().replace('+00:00', 'Z')


def read_clock(root: Path, selected=None, now=None):
    """Return clock fields and recorded proved-event count; all I/O is read-only.

    Repeated ingestion starts do not reset the clock. The earliest dated start
    and first dated end bound it; later starts cannot reopen a closed identity.
    Invalid archive evidence makes the window unknown rather than guessing.
    """
    now = now or datetime.now(timezone.utc)
    sid, identity_source = resolve_session(root, selected)
    result = dict(session_id=sid, session_identity_source=identity_source,
                  session_state='unknown', session_started_at=None,
                  session_ended_at=None, session_elapsed_min=None,
                  session_clock_source='unknown', session_clock_reason=None,
                  session_start_source=None, session_end_source=None,
                  session_proofs=None, session_proofs_source='unknown',
                  ts=iso(now))

    def unknown(reason):
        result['session_clock_reason'] = reason
        return result

    if sid is None:
        return unknown('No valid selected numbered-session identity')
    directory = root / 'JOURNAL/events' / sid
    if any(path.is_symlink() for path in (root / 'JOURNAL', root / 'JOURNAL/events', directory)):
        return unknown('Invalid session event archive path')
    if not directory.is_dir():
        return unknown('No dated event archive for the selected session')
    events = []
    try:
        for path in directory.glob('*.json'):
            if path.is_symlink():
                return unknown('Invalid session event archive path')
            event = json.loads(path.read_text())
            validate_event(event)
            if event.get('session_id') != sid or event['event_id'] != path.stem:
                return unknown('Session event identity disagrees with its archive path')
            stamp = datetime.fromisoformat(event['timestamp'].replace('Z', '+00:00'))
            if stamp > now:
                return unknown('Session event timestamp is in the future')
            if event['type'] in ('session_start', 'session_end'):
                target = re.fullmatch(r'(?:session[_-])?([1-9][0-9]*)', event.get('target', ''))
                if not target or target.group(1) != sid:
                    return unknown('Session boundary target disagrees with its identity')
            events.append((stamp, path.relative_to(root).as_posix(), event))
    except (OSError, ValueError, TypeError, AttributeError, RecursionError, OverflowError):
        return unknown('Invalid or unreadable dated session event archive')
    starts = sorted((stamp, path) for stamp, path, e in events if e['type'] == 'session_start')
    ends = sorted((stamp, path) for stamp, path, e in events if e['type'] == 'session_end')
    if not starts:
        return unknown('No dated start for the selected session')
    start, start_path = starts[0]
    if ends and ends[0][0] < start:
        return unknown('Session end precedes its first dated start')
    end, end_path = ends[0] if ends else (None, None)
    finish = end or now
    revised_event_ids = set()
    cdir = root / 'JOURNAL/continuity'
    if cdir.is_dir() and not cdir.is_symlink():
        for cpath in cdir.glob('*.json'):
            try:
                if cpath.is_symlink():
                    continue
                rec = json.loads(cpath.read_text())
                if (rec.get('kind') == 'followup' and rec.get('status') == 'revised'
                        and isinstance(rec.get('subject'), dict)
                        and rec['subject'].get('kind') == 'event'
                        and rec['subject'].get('id')):
                    revised_event_ids.add(rec['subject']['id'])
            except Exception:
                pass
    open_sorrys = set()
    sdb = root / '.sorry-db'
    if sdb.is_file() and not sdb.is_symlink():
        try:
            for item in json.loads(sdb.read_text()).get('sorrys', []):
                if item.get('status') != 'done' and item.get('decl_name'):
                    open_sorrys.add(item['decl_name'])
        except Exception:
            pass
    count = len({e['event_id'] for stamp, _, e in events
                 if e['type'] == 'proved' and start <= stamp <= finish
                 and e['event_id'] not in revised_event_ids
                 and e.get('target') not in open_sorrys})
    result.update(session_state='completed' if end else 'active',
                  session_started_at=iso(start), session_ended_at=iso(end) if end else None,
                  session_elapsed_min=int((finish - start).total_seconds() // 60),
                  session_clock_source='dated-session-events',
                  session_start_source=start_path, session_end_source=end_path,
                  session_proofs=count, session_proofs_source='dated-session-events')
    return result

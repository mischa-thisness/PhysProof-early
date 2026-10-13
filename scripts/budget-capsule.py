#!/usr/bin/env python3
"""
budget-capsule.py — Single-line capsule for the top of the briefing:
                    reset countdown, proof-frontier age, velocity.

Reads JOURNAL/activity.log for:
- Most recent `limits` event — surfaced as a *reset countdown*, not a
  budget. The 5h/7d windows refresh automatically; "time left" is the
  countdown to refresh, not a measure of work capacity. Window state
  never gates work — see scripts/session-loop.sh and CLAUDE.md.
- Most recent `proved` event (age since last proof)
- Fresh, session-bound `vitals` snapshot (project counts and recorded-event velocity)
- Selected session clock from dated JOURNAL/events records
- Session count (how many journals)
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import math
import re
import sys
from pathlib import Path
from typing import Optional, Tuple

from _session_clock import read_clock

LIMITS_RE = re.compile(
    r"^\[(?P<time>[0-9:]+)\]\s+limits\s*\|\s*(?:\|\s*)?5h:(?P<h5u>\d+)/(?P<h5c>\d+)/(?P<h5s>\d+),7d:(?P<d7u>\d+)/(?P<d7c>\d+)/(?P<d7s>\d+)"
)
PROVED_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] proved \| (?P<name>[^|]+)")
VITALS_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] vitals \|\s*\|\s*(?P<json>\{.*)$")
SESSION_START_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] session_start \| session_(?P<n>\d+)")


def vitals_last(lines):
    # vitals is JSON spread over multiple lines in activity.log. Find last start and accumulate.
    for i in range(len(lines) - 1, -1, -1):
        m = VITALS_RE.match(lines[i])
        if re.match(r"^\[[^]]+\]\s+vitals\s*\|", lines[i]) and not m:
            return None
        if m:
            # Accumulate until closing brace
            acc = m.group("json")
            j = i + 1
            while not acc.rstrip().endswith("}") and j < len(lines):
                acc += lines[j]
                j += 1
            try:
                return json.loads(acc)
            except (ValueError, RecursionError):
                return None
    return None


def last_proof_session(lines, journal_dir: Path) -> Optional[Tuple[Optional[int], str]]:
    """Keep the last legacy log target without inventing session attribution.

    Dateless, unattributed log lines can interleave across peers. Neither a
    preceding session_start nor the highest journal filename binds that proof
    to a numbered session. Dated archive attribution is a separate channel.
    """
    for line in reversed(lines):
        match = PROVED_RE.match(line)
        if match:
            return None, match.group('name').strip()
    return None


def count_proofs_tail(lines, window: int = 7000) -> int:
    """Count `proved` events in the last `window` log lines. Rough heuristic:
    activity.log rotates at ~10k lines / day so 7000 ≈ a couple days. Lets
    the capsule answer 'have we been proving things lately?' without a full
    timestamp parse."""
    tail = lines[-window:] if len(lines) > window else lines
    return sum(1 for ln in tail if re.match(r"^\[[0-9:]+\] proved ", ln))


def humanize_seconds(s: int) -> str:
    s = int(s)
    if s < 60:
        return f"{s}s"
    if s < 3600:
        return f"{s // 60}m"
    if s < 86400:
        return f"{s // 3600}h{(s % 3600) // 60}m"
    d, rem = divmod(s, 86400)
    return f"{d}d{rem // 3600}h"


def count_sessions(journal_dir: Path) -> int:
    return len([f for f in journal_dir.glob("session-*.md") if re.match(r"session-\d+\.md$", f.name)])


def sample_age(value, now):
    try:
        stamp = dt.datetime.fromisoformat(value.replace('Z', '+00:00'))
        if stamp.tzinfo is None or stamp.utcoffset() != dt.timedelta(0):
            return None
        age = (now - stamp).total_seconds()
        return age if age >= 0 else None
    except (ValueError, TypeError, AttributeError, OverflowError):
        return None


def valid_velocity(value):
    if value is None:
        return True
    try:
        return type(value) in (int, float) and math.isfinite(value) and value >= 0
    except OverflowError:
        return False


def limits_capsule(lines, now):
    # Only the latest limits record may supply a sample. Do not resurrect an
    # older matching value when the newest record is malformed.
    line = next((ln for ln in reversed(lines) if re.match(r"^\[[^]]+\]\s+limits\s*\|", ln)), '')
    match = LIMITS_RE.match(line)
    if not match:
        return ['limits unavailable (no valid sample)']
    epoch = re.search(r"(?:^|,)ts:(\d+)(?:,|$)", line)
    age = None
    if epoch:
        try:
            age = now.timestamp() - int(epoch.group(1))
            if age < 0:
                age = None
        except (ValueError, OverflowError):
            pass
    freshness = ('sample age unknown' if age is None else
                 f"{'stale sample' if age > 600 else 'sample'} {int(age)}s old")
    bits = []
    for label, prefix in [('5h', 'h5'), ('7d', 'd7')]:
        used, cap, reset = (int(match.group(prefix + suffix)) for suffix in ['u', 'c', 's'])
        utilization = f'{100 * used / cap:g}%' if cap else 'unknown'
        if not cap or age is None:
            reset_text = 'reset countdown unknown'
        elif reset <= age:
            reset_text = 'recorded reset deadline passed; current countdown unknown'
        else:
            reset_text = 'reset in ' + humanize_seconds(int(reset - age))
        bits.append(f'{label} utilization {utilization}, {reset_text} ({freshness})')
    return bits


def render_capsule(lines, journal_dir, selected=None, now=None):
    now = now or dt.datetime.now(dt.timezone.utc)
    clock = read_clock(journal_dir.resolve().parent, selected=selected, now=now)
    cur_session = int(clock['session_id']) if clock['session_id'] else None
    bits = [f"session {cur_session if cur_session is not None else 'unknown'}"]
    bits.extend(limits_capsule(lines, now))
    last_proof = last_proof_session(lines, journal_dir)
    if last_proof:
        last_sess, last_name = last_proof
        if last_sess is None or cur_session is None:
            age_str = 'session attribution unknown'
        else:
            gap = cur_session - last_sess
            age_str = ('this session' if gap == 0 else '1 session ago' if gap == 1
                       else f'{gap} sessions ago' if gap > 0 else 'outside selected session')
        short_name = last_name[:60] + ('…' if len(last_name) > 60 else '')
        bits.append(f"last recorded proof: session {last_sess if last_sess is not None else 'unknown'} "
                    f"({age_str}, `{short_name}`)")
    else:
        bits.append('last proof: none recorded in activity.log')
    elapsed = clock['session_elapsed_min']
    if elapsed is not None:
        bits.append(f"session elapsed {elapsed}m ({clock['session_state']}; dated session events)")
    else:
        bits.append('session elapsed unknown (' + clock['session_clock_reason'] + ')')
    # Legacy snapshots have neither project identity nor a usable source clock.
    # Never label those values as the current session's metrics.
    vit = vitals_last(lines)
    age = sample_age(vit.get('ts'), now) if isinstance(vit, dict) else None
    boundary = clock['session_ended_at'] or clock['session_started_at']
    boundary_age = sample_age(boundary, now)
    velocity = vit.get('proof_velocity_h') if isinstance(vit, dict) else None
    valid_counts = isinstance(vit, dict) and all(
        vit.get(key) is None or (type(vit[key]) is int and vit[key] >= 0)
        for key in ('sorrys_open', 'sorrys_done', 'contagion_count'))
    scoped = (isinstance(vit, dict) and vit.get('schema_version') == 2
              and clock['session_id'] is not None and vit.get('session_id') == clock['session_id']
              and age is not None and age <= 600
              and boundary_age is not None and age <= boundary_age
              and valid_velocity(velocity) and valid_counts
              and clock['session_state'] != 'unknown'
              and vit.get('session_clock_source') == 'dated-session-events'
              and vit.get('session_started_at') == clock['session_started_at']
              and vit.get('session_state') == clock['session_state']
              and vit.get('session_ended_at') == clock['session_ended_at'])
    if scoped:
        if vit.get('sorrys_open') is not None and vit.get('sorrys_done') is not None:
            bits.append(f"open/done {vit['sorrys_open']}/{vit['sorrys_done']} (snapshot {int(age)}s old)")
        if vit.get('proof_velocity_h') is not None:
            bits.append(f"recorded proof velocity {vit['proof_velocity_h']}/h")
        if vit.get('contagion_count') is not None:
            bits.append(f"contagion {vit['contagion_count']}")
    else:
        bits.append('vitals unverified (no fresh session-bound snapshot)')
    bits.append(f"journals banked: {count_sessions(journal_dir)}")
    bits.append(f"`proved` events in recent-tail log: {count_proofs_tail(lines)}")
    return ' · '.join(bits)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--activity-log', default='JOURNAL/activity.log')
    ap.add_argument('--journal-dir', default='JOURNAL')
    ap.add_argument('--session', help='selected project session, supplied by the composer')
    args = ap.parse_args()
    p = Path(args.activity_log)
    lines = p.read_text(encoding='utf-8', errors='replace').splitlines() if p.is_file() else []
    print(render_capsule(lines, Path(args.journal_dir), args.session))
    return 0


if __name__ == "__main__":
    sys.exit(main())

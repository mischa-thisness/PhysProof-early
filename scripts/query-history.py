#!/usr/bin/env python3
"""
query-history.py — Query activity.log and attempt_history by target, type, session.

The activity log has 5000+ streaming JSON events but no query interface.
This script provides structured access to both activity.log events and
.sorry-db attempt_history.

Usage:
  python3 scripts/query-history.py --target integralBounded     # all events for a sorry
  python3 scripts/query-history.py --type proved --since 170    # proof events since session 170
  python3 scripts/query-history.py --type insight               # all insights
  python3 scripts/query-history.py --strategies <name>          # strategies tried on a sorry
  python3 scripts/query-history.py --deadends                   # sorrys with 2+ failures
  python3 scripts/query-history.py --stats                      # event type histogram
  python3 scripts/query-history.py --json                       # machine-readable output
"""

import argparse
import json
import os
import re
import sys
from collections import Counter, defaultdict


# ── Activity log parsing ────────────────────────────────────────────────

LINE_RE = re.compile(
    r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)',
    re.DOTALL
)

def parse_activity_log(path='JOURNAL/activity.log'):
    """Parse activity.log into structured events."""
    if not os.path.exists(path):
        return []

    events = []
    with open(path) as f:
        for line_num, line in enumerate(f, 1):
            line = line.rstrip()
            m = LINE_RE.match(line)
            if not m:
                continue

            time_str, event_type, context, payload_str = m.groups()
            context = context.strip()
            payload_str = payload_str.strip()

            # Try to parse JSON payload
            payload = None
            if payload_str.startswith('{'):
                try:
                    payload = json.loads(payload_str)
                except json.JSONDecodeError:
                    pass

            events.append({
                'time': time_str,
                'type': event_type,
                'context': context,
                'payload_raw': payload_str,
                'payload': payload,
                'line': line_num,
            })

    return events


def parse_multiline_events(path='JOURNAL/activity.log'):
    """Parse activity.log handling multi-line JSON payloads."""
    if not os.path.exists(path):
        return []

    with open(path) as f:
        content = f.read()

    events = []
    # Split on event boundaries (lines starting with [HH:MM:SS])
    parts = re.split(r'(?=^\[\d{2}:\d{2}:\d{2}\])', content, flags=re.MULTILINE)

    for part in parts:
        part = part.strip()
        if not part:
            continue
        m = LINE_RE.match(part)
        if not m:
            continue

        time_str, event_type, context, payload_str = m.groups()
        context = context.strip()
        payload_str = payload_str.strip()

        payload = None
        if payload_str.startswith('{'):
            try:
                payload = json.loads(payload_str)
            except json.JSONDecodeError:
                pass

        events.append({
            'time': time_str,
            'type': event_type,
            'context': context,
            'payload_raw': payload_str[:500],
            'payload': payload,
        })

    return events


# ── Sorry-db attempt history ───────────────────────────────────────────

def load_attempt_histories(path='.sorry-db'):
    """Load attempt_history from sorry-db."""
    if not os.path.exists(path):
        return {}

    with open(path) as f:
        db = json.load(f)

    histories = {}
    for sorry in db.get('sorrys', []):
        name = sorry.get('decl_name', sorry.get('name', ''))
        history = sorry.get('attempt_history', [])
        if name and history:
            histories[name] = {
                'status': sorry.get('status', 'open'),
                'difficulty': sorry.get('difficulty', '?'),
                'file': sorry.get('file', ''),
                'attempts': history,
            }

    return histories


# ── Query functions ────────────────────────────────────────────────────

def query_target(events, histories, target_name):
    """Find all events and attempts related to a target."""
    # Activity log events mentioning target
    matching_events = []
    pattern = re.compile(re.escape(target_name), re.IGNORECASE)
    for e in events:
        if pattern.search(e.get('context', '')) or pattern.search(e.get('payload_raw', '')):
            matching_events.append(e)

    # Attempt history from sorry-db
    attempts = []
    for name, data in histories.items():
        if target_name.lower() in name.lower():
            attempts.append((name, data))

    return matching_events, attempts


def query_type(events, event_type, since_session=None):
    """Filter events by type, optionally since a session number."""
    filtered = [e for e in events if e['type'] == event_type]

    if since_session is not None:
        # Filter by session context if available in payload
        result = []
        for e in filtered:
            p = e.get('payload') or {}
            session = p.get('session')
            if session is None:
                result.append(e)  # include if no session info
            elif isinstance(session, (int, float)) and session >= since_session:
                result.append(e)
        filtered = result

    return filtered


def query_strategies(histories, target_name):
    """Extract strategies tried on a specific target."""
    results = []
    for name, data in histories.items():
        if target_name.lower() in name.lower():
            for attempt in data['attempts']:
                results.append({
                    'sorry': name,
                    'session': attempt.get('session'),
                    'strategy': attempt.get('strategy', ''),
                    'result': attempt.get('result', 'unknown'),
                    'reason': attempt.get('reason', ''),
                })
    return results


def query_deadends(histories):
    """Find sorrys with 2+ failed attempts."""
    deadends = []
    for name, data in histories.items():
        if data['status'] == 'done':
            continue
        failures = [a for a in data['attempts'] if a.get('result') == 'fail']
        if len(failures) >= 2:
            deadends.append({
                'name': name,
                'status': data['status'],
                'difficulty': data['difficulty'],
                'failure_count': len(failures),
                'failures': failures,
            })
    return sorted(deadends, key=lambda x: -x['failure_count'])


def compute_stats(events):
    """Compute event type histogram."""
    type_counts = Counter(e['type'] for e in events)
    return dict(type_counts.most_common())


# ── Output formatting ──────────────────────────────────────────────────

def format_event(e):
    """Format a single event for display."""
    ctx = f" {e['context']}" if e['context'] else ''
    payload = e['payload_raw']
    if len(payload) > 120:
        payload = payload[:120] + '...'
    return f"[{e['time']}] {e['type']}{ctx} | {payload}"


def format_attempt(a):
    """Format a single attempt for display."""
    session = f"session {a.get('session', '?')}"
    result = a.get('result', '?')
    strategy = a.get('strategy', '')
    if len(strategy) > 80:
        strategy = strategy[:80] + '...'
    return f"  {session}: [{result}] {strategy}"


# ── Main ───────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description='Query activity.log and .sorry-db attempt history'
    )
    parser.add_argument('--target', metavar='NAME',
                        help='Find all events/attempts for a sorry name')
    parser.add_argument('--type', metavar='TYPE', dest='event_type',
                        help='Filter activity.log by event type (insight, strategy, discovery, vitals, etc.)')
    parser.add_argument('--since', type=int, metavar='SESSION',
                        help='Only show events from session N onwards')
    parser.add_argument('--strategies', metavar='NAME',
                        help='Show strategies tried on a sorry')
    parser.add_argument('--deadends', action='store_true',
                        help='Show open sorrys with 2+ failed attempts')
    parser.add_argument('--stats', action='store_true',
                        help='Show event type histogram')
    parser.add_argument('--json', action='store_true',
                        help='Machine-readable JSON output')
    parser.add_argument('--activity-log', default='JOURNAL/activity.log',
                        help='Path to activity.log')
    parser.add_argument('--sorry-db', default='.sorry-db',
                        help='Path to sorry-db')
    args = parser.parse_args()

    events = parse_multiline_events(args.activity_log)
    histories = load_attempt_histories(args.sorry_db)

    if args.stats:
        stats = compute_stats(events)
        if args.json:
            json.dump(stats, sys.stdout, indent=2)
        else:
            print(f"Activity log: {len(events)} events\n")
            for event_type, count in sorted(stats.items(), key=lambda x: -x[1]):
                bar = '#' * min(count // 5, 40)
                print(f"  {event_type:20s} {count:5d}  {bar}")
        return

    if args.deadends:
        deadends = query_deadends(histories)
        if args.json:
            json.dump(deadends, sys.stdout, indent=2)
        elif not deadends:
            print("No open sorrys with 2+ failures.")
        else:
            print(f"{len(deadends)} sorrys with repeated failures:\n")
            for d in deadends:
                print(f"  {d['name']} ({d['status']}, {d['difficulty']}) — {d['failure_count']} failures:")
                for f in d['failures']:
                    strategy = f.get('strategy', '')[:80]
                    print(f"    session {f.get('session', '?')}: {strategy}")
                print()
        return

    if args.target:
        matching_events, attempts = query_target(events, histories, args.target)
        if args.json:
            json.dump({
                'target': args.target,
                'activity_events': len(matching_events),
                'attempts': [a[1] for a in attempts],
            }, sys.stdout, indent=2, default=str)
        else:
            print(f"Target: {args.target}\n")
            if attempts:
                for name, data in attempts:
                    print(f"  {name} ({data['status']}, {data['difficulty']})")
                    print(f"  File: {data['file']}")
                    print(f"  Attempts ({len(data['attempts'])}):")
                    for a in data['attempts']:
                        print(format_attempt(a))
                    print()

            if matching_events:
                print(f"Activity log ({len(matching_events)} events):")
                for e in matching_events[-20:]:  # last 20
                    print(f"  {format_event(e)}")
            elif not attempts:
                print("  No events or attempts found.")
        return

    if args.strategies:
        results = query_strategies(histories, args.strategies)
        if args.json:
            json.dump(results, sys.stdout, indent=2, default=str)
        elif not results:
            print(f"No strategies found for '{args.strategies}'")
        else:
            print(f"Strategies for '{args.strategies}':\n")
            for r in results:
                marker = 'OK' if r['result'] == 'success' else 'FAIL' if r['result'] == 'fail' else '??'
                print(f"  [{marker}] session {r['session']}: {r['strategy']}")
        return

    if args.event_type:
        filtered = query_type(events, args.event_type, args.since)
        if args.json:
            json.dump([{'time': e['time'], 'context': e['context'],
                       'payload': e['payload_raw'][:200]} for e in filtered],
                     sys.stdout, indent=2)
        elif not filtered:
            print(f"No '{args.event_type}' events found.")
        else:
            print(f"{len(filtered)} '{args.event_type}' events:\n")
            for e in filtered[-30:]:  # last 30
                print(f"  {format_event(e)}")
        return

    # Default: show summary
    stats = compute_stats(events)
    total_attempts = sum(len(d['attempts']) for d in histories.values())
    deadends = query_deadends(histories)
    print(f"Activity log: {len(events)} events across {len(stats)} types")
    print(f"Attempt history: {total_attempts} attempts across {len(histories)} sorrys")
    print(f"Deadends (2+ failures): {len(deadends)}")
    print(f"\nUse --target, --type, --strategies, --deadends, or --stats for details")


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""
emission-analytics.py — Analyze emission patterns across sessions.

Computes:
  - Proved-per-session trend (rolling 20-session average)
  - Stuck-to-proved conversion rate
  - Event frequency by module and type
  - Anomaly detection (zero-proof sessions, high error rates)
  - Signal quality trend (manual vs automated)

Usage:
  python3 scripts/emission-analytics.py                  # full analysis
  python3 scripts/emission-analytics.py --summary        # one-line for briefing
  python3 scripts/emission-analytics.py --json           # machine-readable
  python3 scripts/emission-analytics.py --trend proved   # trend for specific type
"""

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
ANALYTICS_DB = PROJECT_ROOT / ".emission-analytics.json"

MANUAL_TYPES = {
    'proved', 'strategy', 'pivot', 'stuck', 'insight', 'discovery',
    'milestone', 'pattern', 'translation', 'counterexample', 'axiom_alarm',
    'difficulty_revision', 'attempt', 'code', 'dependency', 'struggle',
    'explain', 'connection', 'wrong', 'question', 'calibration',
    'hypothesis', 'eureka', 'note',
}

AUTO_TYPES = {
    'context', 'limits', 'sysmetrics', 'vitals', 'inverter',
    'pipeline_step', 'lakebuild',
}


def parse_sessions():
    """Parse activity.log into per-session event groups."""
    if not ACTIVITY_LOG.is_file():
        return []

    sessions = []
    current = {'events': [], 'id': None}
    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')

    for line in ACTIVITY_LOG.read_text().splitlines():
        m = line_re.match(line.rstrip())
        if not m:
            continue
        time_str, event_type, context, payload = m.groups()
        event_type = event_type.strip()

        if event_type == 'session_start':
            if current['events']:
                sessions.append(current)
            # Try to extract session number from context/payload
            sid_match = re.search(r'session\s+(\d+)', context + ' ' + payload, re.IGNORECASE)
            current = {
                'events': [],
                'id': int(sid_match.group(1)) if sid_match else len(sessions) + 1,
            }

        current['events'].append({
            'time': time_str,
            'type': event_type,
            'target': context.strip(),
            'message': payload.strip()[:200],
        })

    if current['events']:
        sessions.append(current)

    return sessions


def compute_session_stats(session):
    """Compute stats for a single session."""
    events = session['events']
    total = len(events)

    type_counts = defaultdict(int)
    for e in events:
        type_counts[e['type']] += 1

    manual = sum(type_counts.get(t, 0) for t in MANUAL_TYPES)
    auto = sum(type_counts.get(t, 0) for t in AUTO_TYPES)
    proved = type_counts.get('proved', 0)
    stuck = type_counts.get('stuck', 0)
    errors = type_counts.get('error', 0)

    # Stuck-to-proved tracking
    stuck_targets = {e['target'] for e in events if e['type'] == 'stuck'}
    proved_targets = {e['target'] for e in events if e['type'] == 'proved'}
    stuck_then_proved = stuck_targets & proved_targets

    return {
        'session_id': session['id'],
        'total_events': total,
        'manual_events': manual,
        'auto_events': auto,
        'proved': proved,
        'stuck': stuck,
        'errors': errors,
        'signal_ratio': round(manual / total, 3) if total > 0 else 0,
        'stuck_to_proved': len(stuck_then_proved),
        'stuck_total': len(stuck_targets),
        'type_counts': dict(type_counts),
    }


def compute_trends(session_stats):
    """Compute trends across sessions."""
    if not session_stats:
        return {}

    # Rolling averages (window = 10)
    window = min(10, len(session_stats))

    proved_trend = []
    signal_trend = []
    for i in range(len(session_stats)):
        start = max(0, i - window + 1)
        chunk = session_stats[start:i + 1]
        avg_proved = sum(s['proved'] for s in chunk) / len(chunk)
        avg_signal = sum(s['signal_ratio'] for s in chunk) / len(chunk)
        proved_trend.append(round(avg_proved, 2))
        signal_trend.append(round(avg_signal, 3))

    # Anomalies
    anomalies = []
    for s in session_stats:
        if s['proved'] == 0 and s['manual_events'] > 5:
            anomalies.append(f"Session {s['session_id']}: 0 proofs despite {s['manual_events']} manual events")
        if s['errors'] > 5:
            anomalies.append(f"Session {s['session_id']}: {s['errors']} build errors")
        if s['signal_ratio'] < 0.02 and s['total_events'] > 20:
            anomalies.append(f"Session {s['session_id']}: {s['signal_ratio']:.1%} signal ratio (almost pure telemetry)")

    # Overall stats
    total_proved = sum(s['proved'] for s in session_stats)
    total_stuck = sum(s['stuck_total'] for s in session_stats)
    total_converted = sum(s['stuck_to_proved'] for s in session_stats)

    # Module frequency (from proved events)
    module_proved = defaultdict(int)
    sessions = parse_sessions()
    for sess in sessions:
        for e in sess['events']:
            if e['type'] == 'proved' and e['target']:
                # Extract module from target path
                parts = e['target'].split('.')
                if len(parts) >= 2:
                    module_proved['.'.join(parts[:2])] += 1

    return {
        'sessions_analyzed': len(session_stats),
        'total_proved': total_proved,
        'avg_proved_per_session': round(total_proved / len(session_stats), 2),
        'proved_trend': proved_trend[-20:],
        'signal_trend': signal_trend[-20:],
        'stuck_to_proved_rate': round(total_converted / total_stuck, 3) if total_stuck > 0 else 0,
        'anomalies': anomalies[-10:],
        'top_modules': dict(sorted(module_proved.items(), key=lambda x: -x[1])[:10]),
        'latest_proved_avg': proved_trend[-1] if proved_trend else 0,
        'latest_signal_avg': signal_trend[-1] if signal_trend else 0,
    }


def format_report(trends, recent_stats):
    """Format analytics report."""
    lines = [
        "  Emission Analytics",
        "  " + "="*50,
        f"  Sessions analyzed: {trends['sessions_analyzed']}",
        f"  Total proofs: {trends['total_proved']}",
        f"  Avg proofs/session: {trends['avg_proved_per_session']}",
        f"  Stuck-to-proved rate: {trends['stuck_to_proved_rate']:.1%}",
        f"  Latest signal ratio: {trends['latest_signal_avg']:.1%}",
        "",
    ]

    # Proved trend (sparkline-style)
    if trends['proved_trend']:
        lines.append("  Proved trend (rolling avg, last 20 sessions):")
        for i, val in enumerate(trends['proved_trend'][-20:]):
            bar = '#' * int(val * 5)
            lines.append(f"    {i+1:3d}: {bar:20s} {val:.1f}")

    # Top modules
    if trends.get('top_modules'):
        lines.append("\n  Most proved modules:")
        for mod, count in list(trends['top_modules'].items())[:5]:
            lines.append(f"    {mod:40s} {count}")

    # Anomalies
    if trends.get('anomalies'):
        lines.append("\n  Anomalies:")
        for a in trends['anomalies'][-5:]:
            lines.append(f"    ! {a}")

    # Recent session detail
    if recent_stats:
        lines.append("\n  Recent sessions:")
        for s in recent_stats[-5:]:
            sid = s['session_id'] if s['session_id'] is not None else 0
            lines.append(
                f"    S{sid:>3d}: "
                f"proved={s['proved']:2d}  stuck={s['stuck']:2d}  "
                f"manual={s['manual_events']:3d}  "
                f"signal={s['signal_ratio']:.1%}"
            )

    return '\n'.join(lines)


def save_analytics(trends, session_stats):
    """Save analytics to persistent store."""
    data = {
        'updated': datetime.now().isoformat(),
        'trends': trends,
        'session_stats': [
            {k: v for k, v in s.items() if k != 'type_counts'}
            for s in session_stats[-50:]
        ],
    }
    ANALYTICS_DB.write_text(json.dumps(data, indent=2))


def main():
    parser = argparse.ArgumentParser(description='Emission analytics engine')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='JSON output')
    parser.add_argument('--trend', type=str, help='Show trend for specific event type')
    args = parser.parse_args()

    sessions = parse_sessions()
    session_stats = [compute_session_stats(s) for s in sessions]
    trends = compute_trends(session_stats)

    # Save to persistent store
    save_analytics(trends, session_stats)

    if args.summary:
        print(
            f"  Analytics: {trends['sessions_analyzed']} sessions, "
            f"{trends['total_proved']} proofs, "
            f"{trends['avg_proved_per_session']} avg/session, "
            f"stuck->proved {trends['stuck_to_proved_rate']:.0%}"
        )
        return

    if args.json:
        json.dump(trends, sys.stdout, indent=2)
        print()
        return

    if args.trend:
        # Show per-session counts for a specific event type
        print(f"  Trend for '{args.trend}':")
        for s in session_stats[-20:]:
            count = s['type_counts'].get(args.trend, 0)
            bar = '#' * count
            print(f"    S{s['session_id']:>3d}: {bar:30s} {count}")
        return

    print(format_report(trends, session_stats))


if __name__ == '__main__':
    main()

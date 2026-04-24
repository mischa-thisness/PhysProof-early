#!/usr/bin/env python3
"""
emission-compliance.py — Monitor live proof activity emission quality.

Tracks whether sessions emit enough manual proof activity events (the
"thinking events" that show visible reasoning on the dashboard). The
protocol asks for 15 activity events per session; reality is ~5.

Session 310 axis split: the activity log is a union of two streams —
a cognitive stream (proved, strategy, discovery, pivot, ...) and a
continuous telemetry stream (context, limits, vitals, lakebuild, ...).
Telemetry floods the log at ~65s cadence regardless of cognitive work,
so prior to 310 the signal-to-noise denominator was dominated by
telemetry and the 30 % SNR threshold was essentially unreachable.

As of session 310:
  - `cognitive_events`  = total minus telemetry and lifecycle noise
  - `cognitive_ratio`   = manual / cognitive_events  (target ≥ 0.4)
  - `signal_to_noise`   = manual / total             (legacy; kept for continuity)
  - `retro_events`      = auto-emitted via auto-emit-thinking (target prefix `retro:`)
  - manual count EXCLUDES retro events so the score reflects live cognition

Metrics computed:
  - Manual activity event count (proved, strategy, pivot, stuck, etc.)
  - Cognitive ratio (manual / cognitive_events)  — primary SNR signal
  - Signal-to-noise (manual / total)             — legacy, still reported
  - Thinking ratio (wrong/question/pivot/calibration/discovery / total activity)
  - SVG count (creative visualizations)
  - Retro count (auto-emitted thinking events)
  - Per-type breakdown

Usage:
  python3 scripts/emission-compliance.py                    # current session report
  python3 scripts/emission-compliance.py --history          # trend across sessions
  python3 scripts/emission-compliance.py --summary          # one-line for briefing
  python3 scripts/emission-compliance.py --json             # machine-readable
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
COMPLIANCE_DB = PROJECT_ROOT / ".emission-compliance.json"

# Event type classifications
# Session 310: split into primary (documented, recommended) and deprecated
# (accepted for backward compatibility but not in the protocol table).
MANUAL_ACTIVITY_PRIMARY = {
    'strategy', 'discovery', 'pivot', 'stuck', 'counterexample',
    'calibration', 'connection', 'insight', 'pattern', 'explain',
    'milestone', 'proved',
}

# Deprecated but still counted so existing analytics don't break.
MANUAL_ACTIVITY_DEPRECATED = {
    'wrong', 'question', 'translation', 'difficulty_revision',
    'axiom_alarm', 'struggle', 'attempt', 'code', 'dependency',
    'hypothesis', 'eureka', 'note',
}

MANUAL_ACTIVITY_TYPES = MANUAL_ACTIVITY_PRIMARY | MANUAL_ACTIVITY_DEPRECATED

# Thinking types: cognitive events that expose reasoning, not just progress.
# `proved`/`milestone` are progress events; they are manual but not "thinking."
THINKING_TYPES = {
    'wrong', 'question', 'pivot', 'calibration', 'discovery',
    'counterexample', 'connection', 'insight',
}

AUTO_TELEMETRY_TYPES = {
    'context', 'limits', 'sysmetrics', 'vitals', 'inverter',
    'pipeline_step', 'lakebuild',
}

# Lifecycle events (session_start, session_end, briefing, build) are not
# telemetry and not cognitive — they are the scaffolding. Excluded from
# both the cognitive denominator and the manual numerator.
LIFECYCLE_TYPES = {
    'session_start', 'session_end', 'briefing', 'build', 'error',
    'queue_flush', 'emit_queued', 'queue_rotate',
}

# Session 310 retro tag. Targets prefixed with this string indicate the
# event was emitted by auto-emit-thinking.py, not by Claude in the
# cognitive moment. Retro events count toward the live feed but NOT
# toward manual compliance.
RETRO_TARGET_PREFIX = 'retro:'

# Minimum thresholds
MIN_ACTIVITY_EVENTS = 15
MIN_THINKING_EVENTS = 3
MIN_SVG_EVENTS = 1
# Session 310: cognitive ratio replaces the old 30% SNR threshold.
MIN_COGNITIVE_RATIO = 0.40

# Session 311 (Tier 5 of audit): hard floor below which the session is
# flagged ⚠ in end-session.sh output. The 0.10 floor was calibrated from
# the audit observation that recent sessions averaged ~9% and had
# noticeable drops (4.3% on session 306, 4.3% on session 308). Anything
# under 10% is a "mostly-silent session" that should surface a warning
# rather than blend in.
COGNITIVE_RATIO_FLOOR = 0.10


def parse_session_events(activity_path, session_idx=None):
    """Parse activity.log and group events by session.

    If session_idx is None, return only the last (current) session.
    If session_idx is -1, return all sessions.
    """
    if not activity_path.is_file():
        return []

    sessions = []
    current_events = []
    current_session_start = None

    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*([^|]*)\s*\|')

    with open(activity_path) as f:
        for line in f:
            m = line_re.match(line.rstrip())
            if not m:
                # Fallback for legacy single-pipe lines
                legacy = re.match(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|', line.rstrip())
                if not legacy:
                    continue
                time_str, event_type = legacy.groups()
                target = ''
            else:
                time_str, event_type, target = m.groups()
                target = target.strip()

            has_svg = '<svg' in line.lower()
            is_retro = target.startswith(RETRO_TARGET_PREFIX)

            if event_type == 'session_start':
                if current_events:
                    sessions.append({
                        'start_time': current_session_start,
                        'events': current_events,
                    })
                current_events = []
                current_session_start = time_str

            current_events.append({
                'time': time_str,
                'type': event_type,
                'target': target,
                'has_svg': has_svg,
                'is_retro': is_retro,
            })

    # Don't forget the last session
    if current_events:
        sessions.append({
            'start_time': current_session_start,
            'events': current_events,
        })

    if session_idx is None or session_idx == -1:
        return sessions
    elif session_idx < 0:
        idx = len(sessions) + session_idx
        return [sessions[idx]] if 0 <= idx < len(sessions) else []
    else:
        return [sessions[session_idx]] if session_idx < len(sessions) else []


def compute_compliance(events):
    """Compute compliance metrics for a list of events.

    Session 310: cognitive ratio replaces raw SNR as the primary denominator
    signal. Retro-tagged events (auto-emit-thinking) are excluded from the
    manual count but still appear in the type breakdown.
    """
    total = len(events)
    if total == 0:
        return {
            'total_events': 0,
            'cognitive_events': 0,
            'manual_activity': 0,
            'manual_primary': 0,
            'manual_deprecated': 0,
            'retro_events': 0,
            'auto_telemetry': 0,
            'lifecycle_events': 0,
            'thinking_events': 0,
            'svg_count': 0,
            'cognitive_ratio': 0.0,
            'signal_to_noise': 0.0,
            'thinking_ratio': 0.0,
            'activity_score': 0,
            'grade': 'EMPTY',
            'type_breakdown': {},
        }

    def is_manual(e):
        return e['type'] in MANUAL_ACTIVITY_TYPES and not e.get('is_retro')

    manual = [e for e in events if is_manual(e)]
    manual_primary = [e for e in manual if e['type'] in MANUAL_ACTIVITY_PRIMARY]
    manual_deprecated = [e for e in manual if e['type'] in MANUAL_ACTIVITY_DEPRECATED]
    retro = [e for e in events if e.get('is_retro') and e['type'] in MANUAL_ACTIVITY_TYPES]
    auto = [e for e in events if e['type'] in AUTO_TELEMETRY_TYPES]
    lifecycle = [e for e in events if e['type'] in LIFECYCLE_TYPES]
    thinking = [e for e in events if e['type'] in THINKING_TYPES and not e.get('is_retro')]
    svgs = [e for e in events if e.get('has_svg')]
    build_events = [e for e in events if e['type'] in ('build', 'error')]
    session_events = [e for e in events if e['type'] in ('session_start', 'session_end')]

    manual_count = len(manual)
    retro_count = len(retro)
    auto_count = len(auto)
    lifecycle_count = len(lifecycle)
    thinking_count = len(thinking)
    svg_count = len(svgs)

    # Cognitive events = total − telemetry − lifecycle.
    # This is the denominator that matters: of the non-infrastructure
    # events, what fraction carry cognitive content?
    cognitive_events = max(0, total - auto_count - lifecycle_count)
    cognitive_ratio = (manual_count / cognitive_events) if cognitive_events > 0 else 0

    # Legacy SNR (kept for continuity with old dashboards + history DB)
    signal_to_noise = manual_count / total if total > 0 else 0
    thinking_ratio = thinking_count / manual_count if manual_count > 0 else 0

    # Score: 0-100
    # 40 points for activity count (linear up to MIN_ACTIVITY_EVENTS)
    # 30 points for thinking events (linear up to MIN_THINKING_EVENTS)
    # 20 points for cognitive ratio (was SNR — now much more achievable)
    # 10 points for SVGs
    activity_pts = min(40, int(40 * manual_count / MIN_ACTIVITY_EVENTS))
    thinking_pts = min(30, int(30 * thinking_count / MIN_THINKING_EVENTS))
    cognitive_pts = min(20, int(20 * cognitive_ratio / MIN_COGNITIVE_RATIO))
    svg_pts = min(10, 10 if svg_count >= MIN_SVG_EVENTS else 0)
    score = activity_pts + thinking_pts + cognitive_pts + svg_pts

    if score >= 80:
        grade = 'EXCELLENT'
    elif score >= 60:
        grade = 'GOOD'
    elif score >= 40:
        grade = 'FAIR'
    elif score >= 20:
        grade = 'LOW'
    else:
        grade = 'POOR'

    # Type breakdown
    type_counts = {}
    for e in events:
        t = e['type']
        type_counts[t] = type_counts.get(t, 0) + 1

    return {
        'total_events': total,
        'cognitive_events': cognitive_events,
        'manual_activity': manual_count,
        'manual_primary': len(manual_primary),
        'manual_deprecated': len(manual_deprecated),
        'retro_events': retro_count,
        'auto_telemetry': auto_count,
        'lifecycle_events': lifecycle_count,
        'thinking_events': thinking_count,
        'svg_count': svg_count,
        'build_events': len(build_events),
        'session_events': len(session_events),
        'cognitive_ratio': round(cognitive_ratio, 3),
        'signal_to_noise': round(signal_to_noise, 3),
        'thinking_ratio': round(thinking_ratio, 3),
        'activity_score': score,
        'grade': grade,
        'type_breakdown': dict(sorted(type_counts.items(), key=lambda x: -x[1])),
    }


def load_compliance_db():
    """Load historical compliance data."""
    if COMPLIANCE_DB.is_file():
        try:
            return json.loads(COMPLIANCE_DB.read_text())
        except Exception:
            pass
    return {'sessions': [], 'updated': None}


def save_compliance_db(db):
    """Save compliance data."""
    db['updated'] = datetime.now().isoformat()
    COMPLIANCE_DB.write_text(json.dumps(db, indent=2))


def record_session(compliance, session_num=None):
    """Record a session's compliance metrics."""
    db = load_compliance_db()

    entry = {
        'session': session_num,
        'timestamp': datetime.now().isoformat(),
        'score': compliance['activity_score'],
        'grade': compliance['grade'],
        'manual_activity': compliance['manual_activity'],
        'thinking_events': compliance['thinking_events'],
        'svg_count': compliance['svg_count'],
        'signal_to_noise': compliance['signal_to_noise'],
    }

    # Avoid duplicate session entries
    if session_num is not None:
        db['sessions'] = [s for s in db['sessions'] if s.get('session') != session_num]

    db['sessions'].append(entry)
    # Keep last 50 sessions
    db['sessions'] = db['sessions'][-50:]
    save_compliance_db(db)


def format_report(compliance, session_label="Current session"):
    """Format a human-readable compliance report."""
    c = compliance
    lines = [
        f"  Emission Compliance: {session_label}",
        f"  {'='*50}",
        f"  Score: {c['activity_score']}/100 ({c['grade']})",
        f"",
        f"  Manual activity events: {c['manual_activity']}/{MIN_ACTIVITY_EVENTS} target"
        f" ({c.get('manual_primary',0)} primary, {c.get('manual_deprecated',0)} deprecated)",
        f"  Thinking events:        {c['thinking_events']}/{MIN_THINKING_EVENTS} target  (pivot/discovery/calibration/counterexample/connection/insight)",
        f"  SVG visualizations:     {c['svg_count']}/{MIN_SVG_EVENTS} target",
        f"  Cognitive ratio:        {c.get('cognitive_ratio',0):.1%} manual / {c.get('cognitive_events',0)} cognitive (target {MIN_COGNITIVE_RATIO:.0%})",
        f"  Legacy signal-to-noise: {c['signal_to_noise']:.1%} manual / {c['total_events']} total"
        f"  (telemetry={c.get('auto_telemetry',0)}, lifecycle={c.get('lifecycle_events',0)}, retro={c.get('retro_events',0)})",
        f"",
    ]

    if c['manual_activity'] < MIN_ACTIVITY_EVENTS:
        deficit = MIN_ACTIVITY_EVENTS - c['manual_activity']
        lines.append(f"  GAP: {deficit} more activity events needed to meet protocol")
    if c['thinking_events'] < MIN_THINKING_EVENTS:
        deficit = MIN_THINKING_EVENTS - c['thinking_events']
        lines.append(f"  GAP: {deficit} more thinking events needed (pivot/discovery/calibration/...)")
    if c['svg_count'] < MIN_SVG_EVENTS:
        lines.append(f"  GAP: No SVG visualizations emitted this session")
    ratio = c.get('cognitive_ratio', 0.0)
    if ratio < COGNITIVE_RATIO_FLOOR:
        lines.append(f"")
        lines.append(f"  ⚠ FLOOR: cognitive ratio {ratio:.0%} is below the {COGNITIVE_RATIO_FLOOR:.0%} floor.")
        lines.append(f"            This session was mostly silent. Next session: emit "
                     f"thinking events (strategy, discovery, pivot, stuck, wrong, question, "
                     f"calibration, counterexample, connection) as real cognitive moments happen.")

    if c['type_breakdown']:
        lines.append(f"")
        lines.append(f"  Type breakdown:")
        for t, count in list(c['type_breakdown'].items())[:15]:
            marker = '*' if t in MANUAL_ACTIVITY_TYPES else ' '
            lines.append(f"    {marker} {t:25s} {count:4d}")

    return '\n'.join(lines)


def format_trend(db):
    """Format compliance trend across sessions."""
    sessions = db.get('sessions', [])
    if not sessions:
        return "  No compliance history recorded yet."

    lines = ["  Emission Compliance Trend (last 20 sessions):", "  " + "="*50]
    recent = sessions[-20:]
    for s in recent:
        sid = f"session {s.get('session', '?'):>3}" if s.get('session') else "unknown"
        bar_len = s['score'] // 5
        bar = '#' * bar_len + '.' * (20 - bar_len)
        lines.append(f"    {sid}  [{bar}] {s['score']:3d}  {s['grade']:10s}  act={s['manual_activity']}  think={s['thinking_events']}  svg={s['svg_count']}")

    # Compute averages
    avg_score = sum(s['score'] for s in recent) / len(recent)
    avg_activity = sum(s['manual_activity'] for s in recent) / len(recent)
    avg_thinking = sum(s['thinking_events'] for s in recent) / len(recent)
    lines.append(f"")
    lines.append(f"  Averages: score={avg_score:.0f}  activity={avg_activity:.1f}  thinking={avg_thinking:.1f}")

    # Trend direction
    if len(recent) >= 4:
        first_half = sum(s['score'] for s in recent[:len(recent)//2]) / (len(recent)//2)
        second_half = sum(s['score'] for s in recent[len(recent)//2:]) / (len(recent) - len(recent)//2)
        if second_half > first_half + 5:
            lines.append(f"  Trend: IMPROVING (+{second_half - first_half:.0f} pts)")
        elif second_half < first_half - 5:
            lines.append(f"  Trend: DECLINING ({second_half - first_half:.0f} pts)")
        else:
            lines.append(f"  Trend: STABLE")

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Emission compliance monitor')
    parser.add_argument('--history', action='store_true', help='Show trend across sessions')
    parser.add_argument('--summary', action='store_true', help='One-line summary for briefing')
    parser.add_argument('--json', action='store_true', help='Machine-readable output')
    parser.add_argument('--record', type=int, default=None, metavar='N',
                        help='Record compliance for session N')
    args = parser.parse_args()

    if args.history:
        db = load_compliance_db()
        print(format_trend(db))
        return

    # Analyze current (last) session
    sessions = parse_session_events(ACTIVITY_LOG)
    if not sessions:
        print("  No session data found in activity.log")
        return

    last_session = sessions[-1]
    compliance = compute_compliance(last_session['events'])

    if args.record is not None:
        record_session(compliance, args.record)

    if args.summary:
        c = compliance
        gaps = []
        if c['manual_activity'] < MIN_ACTIVITY_EVENTS:
            gaps.append(f"{MIN_ACTIVITY_EVENTS - c['manual_activity']} more activity events")
        if c['thinking_events'] < MIN_THINKING_EVENTS:
            gaps.append(f"{MIN_THINKING_EVENTS - c['thinking_events']} more thinking events")
        if c['svg_count'] < MIN_SVG_EVENTS:
            gaps.append("no SVGs")
        gap_str = f" -- gaps: {', '.join(gaps)}" if gaps else ""
        ratio = c.get('cognitive_ratio', 0.0)
        # Session 311: prominent floor flag for mostly-silent sessions.
        floor_flag = ""
        if ratio < COGNITIVE_RATIO_FLOOR:
            floor_flag = f" ⚠ ratio {ratio:.0%} < {COGNITIVE_RATIO_FLOOR:.0%} floor"
        print(f"  Emission: {c['activity_score']}/100 ({c['grade']}) | "
              f"ratio {ratio:.0%} | {c['manual_activity']} activity, "
              f"{c['thinking_events']} thinking, {c['svg_count']} SVG{gap_str}{floor_flag}")
        return

    if args.json:
        json.dump(compliance, sys.stdout, indent=2)
        print()
        return

    print(format_report(compliance))


if __name__ == '__main__':
    main()

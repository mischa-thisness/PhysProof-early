#!/usr/bin/env python3
"""
emission-analytics.py — Cross-session emission analytics.

Reads the full activity-log corpus (current + archived) plus the two
session-keyed history DBs:

  - `.emission-compliance.json`  (per-session scores, updated by `make end`)
  - `.retrospective.json`        (per-session predictions vs outcomes)

and reports real cross-session trends. The pre-session-269 version only
read the current activity.log, which is rotated at 10000 lines, so it
collapsed 268 sessions into "1 session analyzed."

Computes:
  - Proved-per-session trend (rolling average, from session_id buckets)
  - Stuck-to-proved conversion rate
  - Event frequency by module and type (across all logs)
  - Anomaly detection (zero-proof sessions, high error rates, signal collapse)
  - Signal quality trend (manual vs automated)
  - Compliance-score trend (from .emission-compliance.json)

Usage:
  python3 scripts/emission-analytics.py                  # full analysis
  python3 scripts/emission-analytics.py --summary        # one-line for briefing
  python3 scripts/emission-analytics.py --json           # machine-readable
  python3 scripts/emission-analytics.py --trend proved   # per-session trend
  python3 scripts/emission-analytics.py --no-archive     # current log only
"""

import argparse
import json
import re
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

# Local import — the shared activity-log reader (session 269).
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _atomic_json import write_json  # noqa: E402
from activity_log import iter_events, log_paths  # type: ignore

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ANALYTICS_DB = PROJECT_ROOT / ".emission-analytics.json"
COMPLIANCE_DB = PROJECT_ROOT / ".emission-compliance.json"
RETRO_DB = PROJECT_ROOT / ".retrospective.json"


def _session_sort_key(sid):
    """Session ids are ints, or 'NNNm' strings for the Mac line's sessions
    902-905 re-keyed at the 2026-09-18 merge. Sort numerically, the m
    record right after its same-numbered int."""
    m = re.match(r'\d+', str(sid))
    return (int(m.group()) if m else -1, str(sid))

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

# Session 310: lifecycle events are neither cognitive nor telemetry —
# they're the scaffolding. Subtracted from the cognitive denominator.
LIFECYCLE_TYPES = {
    'session_start', 'session_end', 'briefing', 'build', 'error',
    'queue_flush', 'emit_queued', 'queue_rotate',
}

# Targets prefixed with this string were emitted by auto-emit-thinking.py
# (retroactive from diff signals). They count toward the live feed but NOT
# toward the manual-emission compliance score.
RETRO_TARGET_PREFIX = 'retro:'


def load_json(path: Path) -> dict:
    if not path.is_file():
        return {}
    try:
        return json.loads(path.read_text())
    except Exception:
        return {}


def _sane_session(sid) -> bool:
    """Reject impossibly large session ids (the pre-269 `date +%y%m%d`
    fallback in mark-briefing-ingested.sh produced ghost ids like
    260422)."""
    return sid is None or (isinstance(sid, int) and 0 <= sid < 10000)


def collect_session_stats(include_archive: bool = True) -> list[dict]:
    """Group events by session_id and compute per-session stats."""
    buckets: dict = {}
    order: list = []

    for e in iter_events(include_archive=include_archive):
        sid = e.get("session_id")
        if not _sane_session(sid):
            sid = None  # fold ghost ids into the orphan bucket
        if sid not in buckets:
            buckets[sid] = {
                "session_id": sid,
                "events": [],
                "type_counts": defaultdict(int),
            }
            order.append(sid)
        buckets[sid]["events"].append(e)
        buckets[sid]["type_counts"][e["type"]] += 1

    stats = []
    for sid in order:
        bucket = buckets[sid]
        events = bucket["events"]
        tc = bucket["type_counts"]
        total = len(events)
        # Session 310: distinguish retro-tagged events (auto-emitted) from
        # live cognition. Retro events count toward totals but not toward
        # manual_events for compliance purposes.
        live_manual_events = [
            e for e in events
            if e['type'] in MANUAL_TYPES
            and not e.get('target', '').startswith(RETRO_TARGET_PREFIX)
        ]
        retro_events = [
            e for e in events
            if e.get('target', '').startswith(RETRO_TARGET_PREFIX)
        ]
        manual = len(live_manual_events)
        auto = sum(tc.get(t, 0) for t in AUTO_TYPES)
        lifecycle = sum(tc.get(t, 0) for t in LIFECYCLE_TYPES)
        cognitive_events = max(0, total - auto - lifecycle)
        proved = tc.get('proved', 0)
        stuck = tc.get('stuck', 0)
        errors = tc.get('error', 0)

        stuck_targets = {e['target'] for e in events if e['type'] == 'stuck' and e['target']}
        proved_target_list = [e['target'] for e in events if e['type'] == 'proved' and e.get('target')]
        proved_targets = set(proved_target_list)

        stats.append({
            'session_id': sid,
            'total_events': total,
            'cognitive_events': cognitive_events,
            'manual_events': manual,
            'retro_events': len(retro_events),
            'auto_events': auto,
            'lifecycle_events': lifecycle,
            'proved': proved,
            'stuck': stuck,
            'errors': errors,
            'signal_ratio': round(manual / total, 3) if total > 0 else 0,
            'cognitive_ratio': round(manual / cognitive_events, 3) if cognitive_events > 0 else 0,
            'stuck_to_proved': len(stuck_targets & proved_targets),
            'stuck_total': len(stuck_targets),
            'type_counts': dict(tc),
            'proved_target_list': proved_target_list,
        })

    # Sort: None (pseudo-session) first, then ascending session_id. Callers
    # expect chronological order, which aligns with ascending id for this
    # project. Ties broken by insertion order.
    def _key(s):
        sid = s['session_id']
        return (0 if sid is None else 1, sid if sid is not None else 0)
    stats.sort(key=_key)
    return stats


def compute_trends(session_stats: list[dict]) -> dict:
    """Compute rolling trends, anomalies, and top modules."""
    # Exclude the pseudo-session (id=None) from trends — it aggregates
    # orphan events that don't belong to a specific session.
    named = [s for s in session_stats if s['session_id'] is not None]
    if not named:
        return {'sessions_analyzed': 0, 'max_session': None}

    window = min(10, len(named))
    proved_trend, signal_trend, cognitive_trend = [], [], []
    for i in range(len(named)):
        start = max(0, i - window + 1)
        chunk = named[start:i + 1]
        proved_trend.append(round(sum(s['proved'] for s in chunk) / len(chunk), 2))
        signal_trend.append(round(sum(s['signal_ratio'] for s in chunk) / len(chunk), 3))
        cognitive_trend.append(round(sum(s.get('cognitive_ratio', 0) for s in chunk) / len(chunk), 3))

    anomalies = []
    for s in named:
        sid = s['session_id']
        if s['proved'] == 0 and s['manual_events'] > 10:
            anomalies.append(f"S{sid}: 0 proofs despite {s['manual_events']} manual events")
        if s['errors'] > 5:
            anomalies.append(f"S{sid}: {s['errors']} build errors")
        # Session 310: cognitive-ratio anomaly replaces raw-SNR anomaly.
        # A cognitive ratio < 0.25 means most non-infrastructure events are
        # still not carrying cognition — the real "near-pure telemetry" signal.
        if s.get('cognitive_ratio', 0) < 0.25 and s.get('cognitive_events', 0) > 10:
            anomalies.append(
                f"S{sid}: {s['cognitive_ratio']:.1%} cognitive ratio "
                f"({s['manual_events']} manual of {s['cognitive_events']} cognitive events)"
            )

    total_proved = sum(s['proved'] for s in named)
    total_stuck = sum(s['stuck_total'] for s in named)
    total_converted = sum(s['stuck_to_proved'] for s in named)

    # Module frequency from proved-event targets collected during collect_session_stats.
    module_proved: dict = defaultdict(int)
    for s in session_stats:
        for tgt in s.get('proved_target_list', []):
            parts = tgt.split('.')
            if len(parts) >= 2:
                module_proved['.'.join(parts[:2])] += 1

    return {
        'sessions_analyzed': len(named),
        # Current event coverage is independent of the preserved closeout
        # score history. Publishing must not backfill that history to make
        # a live header look current.
        'max_session': max(s['session_id'] for s in named),
        'total_proved': total_proved,
        'avg_proved_per_session': round(total_proved / len(named), 2),
        'proved_trend': proved_trend[-20:],
        'signal_trend': signal_trend[-20:],
        'cognitive_trend': cognitive_trend[-20:],
        'stuck_to_proved_rate': round(total_converted / total_stuck, 3) if total_stuck > 0 else 0,
        'anomalies': anomalies[-10:],
        'top_modules': dict(sorted(module_proved.items(), key=lambda x: -x[1])[:10]),
        'latest_proved_avg': proved_trend[-1] if proved_trend else 0,
        'latest_signal_avg': signal_trend[-1] if signal_trend else 0,
        'latest_cognitive_avg': cognitive_trend[-1] if cognitive_trend else 0,
        'orphan_events': sum(s['total_events'] for s in session_stats if s['session_id'] is None),
    }


def compliance_trend_summary() -> dict:
    """Summary of .emission-compliance.json history."""
    db = load_json(COMPLIANCE_DB)
    sessions = [s for s in db.get('sessions', []) if s.get('session') is not None]
    sessions.sort(key=lambda s: _session_sort_key(s['session']))
    if not sessions:
        return {'sessions_recorded': 0}
    recent = sessions[-20:]
    mid = len(recent) // 2
    first = sum(s.get('score', 0) for s in recent[:mid]) / mid if mid else 0
    second = sum(s.get('score', 0) for s in recent[mid:]) / max(1, len(recent) - mid)
    direction = 'stable'
    if second > first + 5:
        direction = 'improving'
    elif second < first - 5:
        direction = 'declining'
    return {
        'sessions_recorded': len(sessions),
        'min_session': sessions[0]['session'],
        'max_session': sessions[-1]['session'],
        'avg_score_last20': round(sum(s.get('score', 0) for s in recent) / len(recent), 1),
        'avg_activity_last20': round(sum(s.get('manual_activity', 0) for s in recent) / len(recent), 1),
        'avg_svgs_last20': round(sum(s.get('svg_count', 0) for s in recent) / len(recent), 1),
        'trend': direction,
        'gap_sessions': _compliance_gaps(sessions),
    }


def _compliance_gaps(sessions: list[dict]) -> list[int]:
    """Find session numbers missing from the contiguous recorded range."""
    if not sessions:
        return []
    # Gaps are an integer-range notion; 'NNNm' ids have no neighbours.
    sids = sorted(s['session'] for s in sessions if isinstance(s['session'], int))
    gaps = []
    for i in range(len(sids) - 1):
        for missing in range(sids[i] + 1, sids[i + 1]):
            gaps.append(missing)
    return gaps


def retrospective_summary() -> dict:
    """Summary of .retrospective.json session history."""
    db = load_json(RETRO_DB)
    sessions = [s for s in db.get('sessions', []) if s.get('session') is not None]
    if not sessions:
        return {'sessions_recorded': 0}
    return {
        'sessions_recorded': len(sessions),
        'min_session': min((s['session'] for s in sessions), key=_session_sort_key),
        'max_session': max((s['session'] for s in sessions), key=_session_sort_key),
    }


def format_report(trends, compliance, retro, recent_stats, include_archive: bool) -> str:
    """Human-readable report."""
    lines = [
        "  Emission Analytics",
        "  " + "=" * 60,
        f"  Corpus: {len(log_paths(include_archive))} log files",
        f"  Sessions analyzed (activity log): {trends.get('sessions_analyzed', 0)}",
        f"  Sessions in compliance DB:        {compliance.get('sessions_recorded', 0)}",
        f"  Sessions in retrospective DB:     {retro.get('sessions_recorded', 0)}",
    ]
    if trends.get('orphan_events'):
        lines.append(f"  Orphan events (no session):       {trends['orphan_events']}")
    lines.append("")

    if trends.get('sessions_analyzed'):
        lines.extend([
            f"  Total proofs in log window:    {trends['total_proved']}",
            f"  Avg proofs/session:            {trends['avg_proved_per_session']}",
            f"  Stuck-to-proved rate:          {trends['stuck_to_proved_rate']:.1%}",
            f"  Latest signal ratio (legacy):  {trends['latest_signal_avg']:.1%}",
            f"  Latest cognitive ratio (roll): {trends.get('latest_cognitive_avg', 0):.1%}",
            "",
        ])

    if compliance.get('sessions_recorded'):
        lines.extend([
            "  Compliance history:",
            f"    Range:       S{compliance['min_session']}–S{compliance['max_session']} ({compliance['sessions_recorded']} recorded)",
            f"    Last-20 avg: score={compliance['avg_score_last20']}/100  activity={compliance['avg_activity_last20']}  svgs={compliance['avg_svgs_last20']}",
            f"    Trend:       {compliance['trend'].upper()}",
        ])
        gaps = compliance.get('gap_sessions') or []
        if gaps:
            gap_str = ', '.join(f"S{g}" for g in gaps[:10])
            more = f" (+{len(gaps) - 10} more)" if len(gaps) > 10 else ''
            lines.append(f"    Missing:     {gap_str}{more}")
        lines.append("")

    # Rolling proved trend (sparkline-style)
    if trends.get('proved_trend'):
        lines.append("  Rolling proved-per-session (last 20):")
        for i, val in enumerate(trends['proved_trend']):
            bar = '#' * int(val * 2)
            lines.append(f"    {i + 1:3d}: {bar:30s} {val:.1f}")
        lines.append("")

    if trends.get('top_modules'):
        lines.append("  Most-proved modules (activity log):")
        for mod, count in list(trends['top_modules'].items())[:8]:
            lines.append(f"    {mod:40s} {count}")
        lines.append("")

    if trends.get('anomalies'):
        lines.append("  Anomalies:")
        for a in trends['anomalies'][-5:]:
            lines.append(f"    ! {a}")
        lines.append("")

    if recent_stats:
        lines.append("  Recent session stats (activity log):")
        for s in recent_stats[-8:]:
            sid = s['session_id']
            label = f"S{sid:>3}" if sid is not None else "S  -"
            lines.append(
                f"    {label}: "
                f"proved={s['proved']:2d}  stuck={s['stuck']:2d}  "
                f"manual={s['manual_events']:3d}  "
                f"signal={s['signal_ratio']:.1%}  events={s['total_events']:4d}"
            )

    return '\n'.join(lines)


def save_analytics(trends, compliance, retro, session_stats):
    data = {
        'updated': datetime.now().isoformat(),
        'trends': trends,
        'compliance': compliance,
        'retrospective': retro,
        'session_stats': [
            {k: v for k, v in s.items() if k not in ('type_counts', 'proved_target_list')}
            for s in session_stats[-50:]
        ],
    }
    write_json(ANALYTICS_DB, data, indent=2)


def auto_backfill_gaps():
    """Session 310: auto-backfill any compliance gaps as part of analytics.

    Prior to 310, 10 of 50 recent sessions (20 %) silently dropped from
    the compliance DB because `make end` paths crashed or skipped the
    record step. analytics now calls backfill-compliance.py in --apply
    mode before aggregating, closing gaps without a separate make target.
    Best-effort; never raises.
    """
    try:
        import subprocess as _sp
        _sp.run(
            ['python3', str(PROJECT_ROOT / 'scripts' / 'backfill-compliance.py'), '--apply'],
            capture_output=True, timeout=30,
        )
    except Exception:
        pass


def main():
    parser = argparse.ArgumentParser(description='Cross-session emission analytics')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='JSON output')
    parser.add_argument('--trend', type=str, help='Per-session count trend for a specific event type')
    parser.add_argument('--no-archive', action='store_true', help='Only read current activity.log')
    parser.add_argument('--rebuild', action='store_true', help='Force rebuild even without changes')
    parser.add_argument('--no-backfill', action='store_true', help='Skip the auto-backfill step (session 310)')
    args = parser.parse_args()

    include_archive = not args.no_archive

    # Session 310: close compliance gaps BEFORE summarising so the missing-
    # sessions list reflects actual gaps, not stale ones.
    if not args.no_backfill:
        auto_backfill_gaps()

    session_stats = collect_session_stats(include_archive=include_archive)
    trends = compute_trends(session_stats)
    compliance = compliance_trend_summary()
    retro = retrospective_summary()

    save_analytics(trends, compliance, retro, session_stats)

    if args.summary:
        print(
            f"  Analytics: {trends.get('sessions_analyzed', 0)} log-sessions "
            f"/ {compliance.get('sessions_recorded', 0)} compliance-sessions, "
            f"{trends.get('total_proved', 0)} proofs in window, "
            f"avg {trends.get('avg_proved_per_session', 0)}/session, "
            f"compliance-trend {compliance.get('trend', 'n/a')}"
        )
        return

    if args.json:
        json.dump({
            'trends': trends,
            'compliance': compliance,
            'retrospective': retro,
            'recent_sessions': session_stats[-20:],
        }, sys.stdout, indent=2, default=str)
        print()
        return

    if args.trend:
        print(f"  Trend for '{args.trend}' (per session):")
        for s in session_stats[-30:]:
            sid = s['session_id']
            label = f"S{sid:>3}" if sid is not None else "S  -"
            count = s['type_counts'].get(args.trend, 0)
            bar = '#' * min(count, 40)
            print(f"    {label}: {bar:40s} {count}")
        return

    print(format_report(trends, compliance, retro, session_stats, include_archive))


if __name__ == '__main__':
    main()

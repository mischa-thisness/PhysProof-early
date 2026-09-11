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
  python3 scripts/emission-compliance.py --record N [--force-record]
  python3 scripts/emission-compliance.py --db PATH --activity-log PATH   # test seams

Session 903 (prop-2026-08-19-002): `--record N` no longer lets the LAST
close-out own the row. record_session() used to drop any prior entry for N
and append — so a second `make end`, measuring the near-empty post-close-out
window, replaced the session's true record (s851: 100/100 became 22/100).
Now an existing record with strictly more manual activity is KEPT (and an
incoming window with zero manual activity never replaces anything); the
script says so with both windows' start times; `--force-record` overrides.
Every score is printed next to `window since <event> at HH:MM` so a reader
can see which window produced it.
"""

import argparse
import json
import os
import re
import sys
import tempfile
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
    # Session 614: capture currently-invisible cognition (the audit found
    # 0/226 events naming a surprise or an abandoned approach).
    'surprise', 'deadend',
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
    # Session 614: surprise (a mind updating) and deadend (a search made
    # visible) are the purest thinking signals — the ones the audit found
    # entirely absent.
    'surprise', 'deadend', 'stuck', 'strategy', 'pattern',
}

AUTO_TELEMETRY_TYPES = {
    'context', 'limits', 'sysmetrics', 'vitals', 'inverter',
    'pipeline_step', 'lakebuild',
}

# Cognitive / result events that should carry a Plain-Language Gloss (an
# everyday-objects analogy). Mirrors PLG_REQUIRED_TYPES in emission-schema.py.
# docs/PLAIN-LANGUAGE-PROTOCOL.md.
PLG_REQUIRED_TYPES = {
    'proved', 'milestone', 'discovery', 'insight', 'connection', 'counterexample',
}

# Session 614: decoration. Auto-celebration / briefing SVG strips route to
# `figure` (see emit.sh). They are real feed content but NOT cognition —
# excluded from the cognitive denominator and never counted as manual.
DECORATION_TYPES = {'figure'}

# Session 614: watchdog/backfill IMPOSTORS. The audit found the three
# richest-SOUNDING cognitive types were 75–100% machine noise wearing a
# cognitive type name: `stuck|session_gap_detector|missing journal numbers…`
# (26/30 byte-identical), `calibration|loop_iter…|[auto] iteration N closed`
# (21/21), and the `strategy|…|briefing ingested; specific strategy events
# to follow` stub (21/28). These do NOT count toward manual cognition.
WATCHDOG_TARGETS = {'session_gap_detector', 'journal_quality'}
WATCHDOG_TARGET_PREFIXES = ('loop_iter', 'autopilot', 'pulse')
WATCHDOG_MESSAGE_MARKERS = (
    '[auto]',
    'specific strategy events to follow',
    'briefing ingested',
)


def is_watchdog(event_type, target, message):
    """True if an event wears a cognitive type but is machine backfill/noise.

    Keeps the cognitive stream honest: a viewer scanning for reasoning
    should not hit the same 'missing journal numbers 499..506' 26 times,
    and a session should not score its floor off auto-generated stubs.
    """
    t = (target or '').lower()
    msg = (message or '').lower()
    if t in WATCHDOG_TARGETS:
        return True
    if any(t.startswith(p) for p in WATCHDOG_TARGET_PREFIXES):
        return True
    if any(marker in msg for marker in WATCHDOG_MESSAGE_MARKERS):
        return True
    return False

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

# AXLE (Axiom Lean Engine) advisory-oracle events use the `axle:<verb>/<decl>`
# target. They are FEED-VISIBLE (real proof activity) but excluded from the
# MANUAL-cognition count — AXLE is machine activity, not Claude's reasoning, so
# it must not inflate the live-cognition score (mirrors the retro: exclusion).
AXLE_TARGET_PREFIX = 'axle:'

# Minimum thresholds
MIN_ACTIVITY_EVENTS = 15
MIN_THINKING_EVENTS = 3
MIN_SVG_EVENTS = 1
# Session 310: cognitive ratio replaces the old 30% SNR threshold.
MIN_COGNITIVE_RATIO = 0.40

# Session 614 scoring saturations. The audit found the old curve saturated
# at ~10 events (act=10/think=3/svg=1 → 86 EXCELLENT) with ZERO marginal
# reward beyond — actively discouraging "emit more". The new curve makes
# VOLUME the dominant term (full credit only at 15) and adds diversity +
# richness so a thin-but-pure stream of stubs can't out-score a deep one.
THINKING_SATURATION = 6      # thinking events for full thinking credit
DIVERSITY_SATURATION = 5     # distinct cognitive types for full diversity credit
RICHNESS_SATURATION = 5      # rich (>120 char) manual events for full richness credit
RICH_MSG_CHARS = 120         # a "rich" message carries the reasoning, not just a name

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

    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*([^|]*)\s*\|\s*(.*)$')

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
                message = ''
            else:
                time_str, event_type, target, message = m.groups()
                target = target.strip()
                message = message.strip()

            has_svg = '<svg' in line.lower()
            is_retro = target.startswith(RETRO_TARGET_PREFIX)
            is_axle = target.startswith(AXLE_TARGET_PREFIX)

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
                'message': message,
                'msg_len': len(message),
                'has_svg': has_svg,
                # Plain-Language Gloss present: emit.sh folds the analogy into
                # the log line as "<formal> || <analogy>" (or it rode in via the
                # || message shorthand). docs/PLAIN-LANGUAGE-PROTOCOL.md.
                'has_plg': '||' in message,
                'is_retro': is_retro,
                'is_axle': is_axle,
                'is_watchdog': is_watchdog(event_type, target, message),
            })

    # Don't forget the last session
    if current_events:
        sessions.append({
            'start_time': current_session_start,
            'events': current_events,
        })

    if session_idx is None:
        # Default: only the last (current) session, per the docstring —
        # the code used to return ALL sessions here, so a caller trusting
        # the documented contract would silently aggregate the entire
        # activity.log history into one report.
        return sessions[-1:]
    elif session_idx == -1:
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

    # Session 614: a manual cognitive event is one that wears a cognitive
    # type AND is neither retro-backfill NOR watchdog/auto noise.
    def is_manual(e):
        return (e['type'] in MANUAL_ACTIVITY_TYPES
                and not e.get('is_retro')
                and not e.get('is_axle')
                and not e.get('is_watchdog'))

    manual = [e for e in events if is_manual(e)]
    manual_primary = [e for e in manual if e['type'] in MANUAL_ACTIVITY_PRIMARY]
    manual_deprecated = [e for e in manual if e['type'] in MANUAL_ACTIVITY_DEPRECATED]
    retro = [e for e in events if e.get('is_retro') and e['type'] in MANUAL_ACTIVITY_TYPES]
    watchdog = [e for e in events
                if e.get('is_watchdog') and not e.get('is_retro')
                and e['type'] in MANUAL_ACTIVITY_TYPES]
    auto = [e for e in events if e['type'] in AUTO_TELEMETRY_TYPES]
    lifecycle = [e for e in events if e['type'] in LIFECYCLE_TYPES]
    decoration = [e for e in events if e['type'] in DECORATION_TYPES]
    thinking = [e for e in events
                if e['type'] in THINKING_TYPES
                and not e.get('is_retro') and not e.get('is_watchdog')]
    svgs = [e for e in events if e.get('has_svg')]
    build_events = [e for e in events if e['type'] in ('build', 'error')]
    session_events = [e for e in events if e['type'] in ('session_start', 'session_end')]

    manual_count = len(manual)
    retro_count = len(retro)
    watchdog_count = len(watchdog)
    auto_count = len(auto)
    lifecycle_count = len(lifecycle)
    decoration_count = len(decoration)
    thinking_count = len(thinking)
    svg_count = len(svgs)

    # Cognitive events = total − telemetry − lifecycle − decoration.
    # This is the denominator that matters: of the non-infrastructure
    # events, what fraction carry cognitive content?
    cognitive_events = max(0, total - auto_count - lifecycle_count - decoration_count)
    cognitive_ratio = (manual_count / cognitive_events) if cognitive_events > 0 else 0

    # Legacy SNR (kept for continuity with old dashboards + history DB)
    signal_to_noise = manual_count / total if total > 0 else 0
    thinking_ratio = thinking_count / manual_count if manual_count > 0 else 0

    # Session 614 richness signals: a feed of 15 one-word `note` stubs must
    # not out-score 8 deep discoveries. Diversity and richness make that real.
    distinct_cognitive_types = len({e['type'] for e in manual_primary})
    # A Plain-Language Gloss adds real substance even in a short message, so a
    # PLG-bearing event counts as rich regardless of length.
    rich_count = len([e for e in manual
                      if e.get('msg_len', 0) > RICH_MSG_CHARS or e.get('has_plg')])

    # Plain-Language Gloss coverage among required cognitive/result types.
    plg_required = [e for e in manual if e['type'] in PLG_REQUIRED_TYPES]
    plg_covered = [e for e in plg_required if e.get('has_plg')]
    plg_missing_evts = [e for e in plg_required if not e.get('has_plg')]
    plg_coverage = (len(plg_covered) / len(plg_required)) if plg_required else 1.0

    # Score: 0-100, rebalanced session 614 to reward VOLUME + RICHNESS +
    # DIVERSITY rather than saturate at ~10 events.
    #   45 — activity volume (linear up to 15; the dominant term)
    #   25 — thinking events (linear up to THINKING_SATURATION = 6)
    #   10 — type diversity (distinct primary cognitive types, up to 5)
    #   10 — message richness (manual events > 120 chars, up to 5)
    #   10 — at least one figure/SVG visualization
    activity_pts = min(45, 45 * manual_count // MIN_ACTIVITY_EVENTS)
    thinking_pts = min(25, 25 * thinking_count // THINKING_SATURATION)
    diversity_pts = min(10, 10 * distinct_cognitive_types // DIVERSITY_SATURATION)
    richness_pts = min(10, 10 * rich_count // RICHNESS_SATURATION)
    svg_pts = 10 if svg_count >= MIN_SVG_EVENTS else 0
    score = activity_pts + thinking_pts + diversity_pts + richness_pts + svg_pts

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
        'watchdog_events': watchdog_count,
        'auto_telemetry': auto_count,
        'lifecycle_events': lifecycle_count,
        'decoration_events': decoration_count,
        'thinking_events': thinking_count,
        'distinct_cognitive_types': distinct_cognitive_types,
        'rich_events': rich_count,
        'plg_required': len(plg_required),
        'plg_covered': len(plg_covered),
        'plg_missing': len(plg_missing_evts),
        'plg_coverage': round(plg_coverage, 3),
        'svg_count': svg_count,
        'build_events': len(build_events),
        'session_events': len(session_events),
        'cognitive_ratio': round(cognitive_ratio, 3),
        'signal_to_noise': round(signal_to_noise, 3),
        'thinking_ratio': round(thinking_ratio, 3),
        'score_breakdown': {
            'activity': activity_pts, 'thinking': thinking_pts,
            'diversity': diversity_pts, 'richness': richness_pts, 'svg': svg_pts,
        },
        'activity_score': score,
        'grade': grade,
        'type_breakdown': dict(sorted(type_counts.items(), key=lambda x: -x[1])),
    }


def load_compliance_db():
    """Load historical compliance data.

    A corrupt DB is backed up (.emission-compliance.json.corrupt) and
    loudly reported instead of being silently reset — the next
    record_session would otherwise write the empty structure over up to
    50 sessions of compliance history.
    """
    if COMPLIANCE_DB.is_file():
        try:
            return json.loads(COMPLIANCE_DB.read_text())
        except Exception as exc:
            backup = COMPLIANCE_DB.with_name(COMPLIANCE_DB.name + '.corrupt')
            try:
                os.replace(COMPLIANCE_DB, backup)
                print(f"  WARNING: {COMPLIANCE_DB.name} is corrupt ({exc}); "
                      f"backed up to {backup.name}, reinitializing",
                      file=sys.stderr)
            except OSError as backup_exc:
                print(f"  WARNING: {COMPLIANCE_DB.name} is corrupt ({exc}) "
                      f"and could not be backed up ({backup_exc})",
                      file=sys.stderr)
    return {'sessions': [], 'updated': None}


def save_compliance_db(db):
    """Save compliance data atomically (tmp + os.replace) — an interrupt
    mid-write must not leave a truncated/corrupt DB."""
    db['updated'] = datetime.now().isoformat()
    # s903: the temp file lives beside the DB (not PROJECT_ROOT) so os.replace
    # is a same-filesystem rename when --db points elsewhere.
    with tempfile.NamedTemporaryFile('w', dir=str(COMPLIANCE_DB.parent),
                                     suffix='.emission-compliance.tmp',
                                     delete=False) as tmp:
        tmp.write(json.dumps(db, indent=2))
        tmp_path = tmp.name
    os.replace(tmp_path, COMPLIANCE_DB)


def window_since(session):
    """Provenance of a measured window: `<event> at HH:MM`.

    Windows are opened by `session_start` (parse_session_events); a window
    with no opener is the head of a rotated log. If the window runs past a
    `session_end` — the post-close-out case of prop-2026-08-19-002 — say so,
    because the score then counts events from BOTH sides of a close-out.
    """
    if not session:
        return 'unknown window'
    events = session.get('events') or []
    start = session.get('start_time')
    if start:
        label = f"session_start at {start[:5]}"
    elif events:
        label = f"log head at {events[0]['time'][:5]} (no session_start — rotated log?)"
    else:
        return 'empty window'
    ends = [e['time'] for e in events if e['type'] == 'session_end']
    if ends:
        label += f", past session_end at {ends[-1][:5]}"
    return label


def record_session(compliance, session_num=None, window=None, force=False):
    """Record a session's compliance metrics.

    Returns (written, note). `window` is the parsed session dict the
    compliance was computed from (for provenance). Session 903: when a
    record for `session_num` already exists and it saw strictly more manual
    activity than this window — or this window saw none — the existing
    record is KEPT and `note` explains which two windows were compared.
    `force=True` (CLI `--force-record`) restores last-write-wins.
    """
    db = load_compliance_db()
    since = window_since(window)

    entry = {
        'session': session_num,
        'timestamp': datetime.now().isoformat(),
        'score': compliance['activity_score'],
        'grade': compliance['grade'],
        'manual_activity': compliance['manual_activity'],
        'thinking_events': compliance['thinking_events'],
        'svg_count': compliance['svg_count'],
        'signal_to_noise': compliance['signal_to_noise'],
        'window_since': since,
    }

    if session_num is not None:
        existing = [s for s in db['sessions'] if s.get('session') == session_num]
        if existing and not force:
            prior = existing[-1]
            prior_act = prior.get('manual_activity', 0) or 0
            new_act = entry['manual_activity']
            if prior_act > new_act or new_act == 0:
                note = (f"  Emission record for session {session_num} KEPT: existing "
                        f"{prior.get('score', '?')}/100 ({prior_act} activity, window since "
                        f"{prior.get('window_since', 'unrecorded')}) outranks this run's "
                        f"{entry['score']}/100 ({new_act} activity, window since {since}); "
                        f"--force-record replaces it")
                return False, note
        # Avoid duplicate session entries (last write wins from here on)
        db['sessions'] = [s for s in db['sessions'] if s.get('session') != session_num]

    db['sessions'].append(entry)
    # Keep last 50 sessions
    db['sessions'] = db['sessions'][-50:]
    save_compliance_db(db)
    return True, f"  Emission record for session {session_num} written (window since {since})"


def format_report(compliance, session_label="Current session", since=None):
    """Format a human-readable compliance report."""
    c = compliance
    since_str = f"  window since {since}" if since else ""
    lines = [
        f"  Emission Compliance: {session_label}",
        f"  {'='*50}",
        f"  Score: {c['activity_score']}/100 ({c['grade']}){since_str}",
        f"",
        f"  Manual activity events: {c['manual_activity']}/{MIN_ACTIVITY_EVENTS} target"
        f" ({c.get('manual_primary',0)} primary, {c.get('manual_deprecated',0)} deprecated)",
        f"  Thinking events:        {c['thinking_events']}/{MIN_THINKING_EVENTS} target  (surprise/deadend/pivot/discovery/stuck/calibration/connection/...)",
        f"  Type diversity:         {c.get('distinct_cognitive_types',0)}/{DIVERSITY_SATURATION}  distinct cognitive types this session",
        f"  Message richness:       {c.get('rich_events',0)}/{RICHNESS_SATURATION}  events carrying the reasoning (>{RICH_MSG_CHARS} chars)",
        f"  SVG visualizations:     {c['svg_count']}/{MIN_SVG_EVENTS} target",
        f"  Cognitive ratio:        {c.get('cognitive_ratio',0):.1%} manual / {c.get('cognitive_events',0)} cognitive (target {MIN_COGNITIVE_RATIO:.0%})",
        f"  Legacy signal-to-noise: {c['signal_to_noise']:.1%} manual / {c['total_events']} total",
        f"  Excluded as non-cognitive: telemetry={c.get('auto_telemetry',0)}, lifecycle={c.get('lifecycle_events',0)},"
        f" decoration={c.get('decoration_events',0)}, retro={c.get('retro_events',0)}, watchdog={c.get('watchdog_events',0)}",
        (lambda b: f"  Score breakdown:        activity={b.get('activity',0)} thinking={b.get('thinking',0)}"
                   f" diversity={b.get('diversity',0)} richness={b.get('richness',0)} svg={b.get('svg',0)}")(c.get('score_breakdown', {})),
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
                        help='Record compliance for session N (keeps an existing record '
                             'that saw more manual activity — see --force-record)')
    parser.add_argument('--force-record', action='store_true',
                        help='With --record: replace the existing record for N even if '
                             'it saw more manual activity than this window')
    parser.add_argument('--db', type=Path, default=None, metavar='PATH',
                        help='Compliance DB to read/write (default .emission-compliance.json)')
    parser.add_argument('--activity-log', type=Path, default=None, metavar='PATH',
                        help='Activity log to measure (default JOURNAL/activity.log)')
    parser.add_argument('--plg-gate', action='store_true',
                        help='Exit 1 if any cognitive/result event this session '
                             'lacks a Plain-Language Gloss. For make integrity; the '
                             'close-out summary stays advisory (never deadlocks the loop).')
    args = parser.parse_args()

    global COMPLIANCE_DB, ACTIVITY_LOG
    if args.db is not None:
        COMPLIANCE_DB = args.db.resolve()
    if args.activity_log is not None:
        ACTIVITY_LOG = args.activity_log.resolve()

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
    since = window_since(last_session)
    compliance['window_since'] = since

    if args.plg_gate:
        c = compliance
        if c.get('plg_missing', 0) == 0:
            print(f"  PLG gate: {c.get('plg_covered', 0)}/{c.get('plg_required', 0)} "
                  f"cognitive/result events carry a plain-language analogy ✓")
            return
        print(f"  PLG gate FAILED: {c['plg_missing']} of {c['plg_required']} "
              f"cognitive/result events shipped without a plain-language analogy.")
        print("  Emit cognitive events with --plg \"<everyday metaphor>\" --plg-conf N "
              "(or '<formal> || <analogy>'); see docs/PLAIN-LANGUAGE-PROTOCOL.md")
        sys.exit(1)

    if args.record is not None:
        written, note = record_session(compliance, args.record,
                                       window=last_session, force=args.force_record)
        if not written or not args.summary:
            print(note)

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
        plg_flag = ""
        if c.get('plg_required', 0) and c.get('plg_missing', 0):
            plg_flag = (f" ⚠ {c['plg_missing']}/{c['plg_required']} cognitive events "
                        f"missing a plain-language analogy")
        print(f"  Emission: {c['activity_score']}/100 ({c['grade']}) | "
              f"window since {since} | "
              f"ratio {ratio:.0%} | {c['manual_activity']} activity, "
              f"{c['thinking_events']} thinking, {c['svg_count']} SVG{gap_str}{floor_flag}{plg_flag}")
        return

    if args.json:
        json.dump(compliance, sys.stdout, indent=2)
        print()
        return

    print(format_report(compliance, since=since))


if __name__ == '__main__':
    main()

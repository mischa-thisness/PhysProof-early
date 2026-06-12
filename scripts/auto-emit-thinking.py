#!/usr/bin/env python3
"""
auto-emit-thinking.py — Auto-generate thinking events from observable signals.

Fills the live feed with intelligence events (pivot, stuck, calibration,
difficulty_revision, discovery) that Claude usually forgets to emit manually.
Derives events from activity.log patterns:

  - Auto-pivot: attempt X then attempt Y without proving X
  - Auto-stuck: 60+ min without a proved event while attempts exist
  - Auto-difficulty-revision: "easy" sorry with 2+ failed attempts
  - Auto-calibration: proved sorry timing vs difficulty rating mismatch
  - Auto-discovery: proved sorry referenced by 5+ other sorry strategies

Session 310: every event emitted here is tagged with target prefix
`retro:` so `emission-compliance.py` and `emission-analytics.py` can
distinguish backfilled events from live cognition. Retro events still
appear in the live feed but do not count toward manual-emission
compliance scores.

Usage:
  python3 scripts/auto-emit-thinking.py                  # analyze + emit
  python3 scripts/auto-emit-thinking.py --dry-run        # show what would emit
  python3 scripts/auto-emit-thinking.py --session-end    # end-of-session calibrations
"""

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"
SORRY_DB = PROJECT_ROOT / ".sorry-db"
EMIT_SCRIPT = PROJECT_ROOT / "scripts" / "emit.sh"
# Track what we've already auto-emitted to avoid duplicates
AUTO_EMIT_STATE = PROJECT_ROOT / ".auto-emit-state.json"


def load_state():
    if AUTO_EMIT_STATE.is_file():
        try:
            return json.loads(AUTO_EMIT_STATE.read_text())
        except Exception:
            pass
    return {'emitted': [], 'last_check': None}


def save_state(state):
    state['last_check'] = datetime.now().isoformat()
    AUTO_EMIT_STATE.write_text(json.dumps(state, indent=2))


def load_sorry_db():
    if not SORRY_DB.is_file():
        return {}
    try:
        return json.loads(SORRY_DB.read_text())
    except Exception:
        return {}


def parse_recent_events(minutes=120):
    """Parse activity.log events from the current session."""
    if not ACTIVITY_LOG.is_file():
        return []

    events = []
    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')
    session_start_idx = -1

    lines = ACTIVITY_LOG.read_text().splitlines()

    # Find last session_start
    for i, line in enumerate(lines):
        if 'session_start' in line:
            session_start_idx = i

    # Parse from session start
    start = max(0, session_start_idx)
    for line in lines[start:]:
        m = line_re.match(line.rstrip())
        if not m:
            continue
        time_str, event_type, context, payload = m.groups()
        events.append({
            'time': time_str,
            'type': event_type.strip(),
            'target': context.strip(),
            'message': payload.strip()[:200],
            'line': line.rstrip(),
        })

    return events


RETRO_TARGET_PREFIX = 'retro:'


def retro_target(target):
    """Prepend the session-310 retro prefix unless already present."""
    if not target:
        return RETRO_TARGET_PREFIX + 'session'
    if target.startswith(RETRO_TARGET_PREFIX):
        return target
    return RETRO_TARGET_PREFIX + target


def emit_event(event_type, target, message, dry_run=False):
    """Emit an event via emit.sh. Session 310: always retro-tagged."""
    target = retro_target(target)
    if dry_run:
        print(f"  [DRY RUN] {event_type} | {target} | {message}")
        return True

    try:
        subprocess.run(
            ['bash', str(EMIT_SCRIPT), event_type, target, message],
            capture_output=True, timeout=10, cwd=str(PROJECT_ROOT)
        )
        return True
    except Exception as e:
        print(f"  Emit failed: {e}", file=sys.stderr)
        return False


COGNITIVE_TYPES = (
    'proved', 'strategy', 'discovery', 'pivot', 'stuck', 'insight',
    'connection', 'calibration', 'pattern', 'surprise', 'deadend',
    'counterexample', 'explain', 'milestone',
)


def _event_minutes(e):
    try:
        h, m, s = e['time'].split(':')
        return int(h) * 60 + int(m) + int(s) / 60.0
    except Exception:
        return 0.0


def _latest_build_error(events):
    """Pull the most recent concrete build error text from the feed, if any."""
    for e in reversed(events):
        if e['type'] in ('error', 'build', 'lakebuild') and e.get('message'):
            msg = e['message']
            mm = re.search(r'([^\s/]+\.lean:\d+:\d+:\s*error[^\n]*)', msg)
            if mm:
                return mm.group(1)[:140]
            if 'error' in msg.lower() and 'clean' not in msg.lower():
                return msg[:140]
    return ''


def _sorry_prose(target):
    """Pull difficulty + strategy prose for a target from sorry-db."""
    db = load_sorry_db()
    for s in db.get('sorrys', []):
        dn = s.get('decl_name', '')
        if dn == target or dn.endswith('.' + target):
            bits = []
            diff = s.get('difficulty', '')
            strat = s.get('strategy', '')
            if diff:
                bits.append(f"rated {diff}")
            if strat:
                bits.append(strat[:120])
            return '; '.join(bits)
    return ''


def _describe_blocker(events, target):
    """Name the ACTUAL blocker — a build error or the sorry's own strategy
    prose — instead of the content-free '[auto] N attempts' template the
    audit flagged (META/emission-audit-2026-06-04.md)."""
    err = _latest_build_error(events)
    if err:
        return f"build error: {err}"
    prose = _sorry_prose(target)
    if prose:
        return prose
    return ''


def detect_idle_during_work(events, state):
    """Emit a `stuck` when proof work is visibly flowing but cognition has
    gone silent for > IDLE_MIN minutes.

    Closes the long cognitive-silence windows the audit found (silences up
    to 954 min while build/attempt activity continued). Carries the real
    blocker, not a template.
    """
    emitted = set(state.get('emitted', []))
    if not events:
        return []

    work = [e for e in events if e['type'] in ('attempt', 'lakebuild', 'build')]
    if len(work) < 4:
        return []
    cog = [e for e in events
           if e['type'] in COGNITIVE_TYPES and '[auto]' not in (e.get('message') or '')]

    now = max(_event_minutes(e) for e in work)
    last_cog = max((_event_minutes(e) for e in cog), default=-999.0)
    idle = now - last_cog
    IDLE_MIN = 10
    if idle < IDLE_MIN:
        return []

    targets = [e['target'] for e in work if e.get('target')]
    target = targets[-1] if targets else 'session'
    # One emit per 10-min window per target.
    key = f"idle:{int(now // 10)}:{target}"
    if key in emitted:
        return []

    blocker = _describe_blocker(events, target)
    msg = f"[auto] {int(idle)}m of build/attempt activity, no reasoning event on {target}"
    if blocker:
        msg += f" — {blocker}"
    return [{'type': 'stuck', 'target': target, 'message': msg, 'key': key}]


def detect_auto_pivots(events, state):
    """Detect pivot patterns: attempt X then attempt Y without proving X."""
    emitted = set(state.get('emitted', []))
    new_events = []

    attempts = [e for e in events if e['type'] == 'attempt']
    proved = {e['target'] for e in events if e['type'] == 'proved'}

    for i in range(len(attempts) - 1):
        curr = attempts[i]
        next_a = attempts[i + 1]

        if curr['target'] and next_a['target'] and curr['target'] != next_a['target']:
            if curr['target'] not in proved:
                key = f"pivot:{curr['target']}:{next_a['target']}"
                if key not in emitted:
                    new_events.append({
                        'type': 'pivot',
                        'target': curr['target'],
                        'message': f"[auto] Switched from {curr['target']} to {next_a['target']} without proving",
                        'key': key,
                    })

    return new_events


def detect_auto_stuck(events, state):
    """Detect stuck patterns: 60+ min without proved, attempts exist."""
    emitted = set(state.get('emitted', []))
    new_events = []

    attempts = [e for e in events if e['type'] in ('attempt', 'strategy')]
    proved = [e for e in events if e['type'] == 'proved']

    if not attempts:
        return []

    # If we have attempts but no proved events in the session, that's stuck
    last_proved_idx = -1
    for i, e in enumerate(events):
        if e['type'] == 'proved':
            last_proved_idx = i

    # Count events after last proved (or from session start)
    events_since_proved = events[last_proved_idx + 1:] if last_proved_idx >= 0 else events
    attempts_since = [e for e in events_since_proved if e['type'] in ('attempt', 'strategy')]

    if len(attempts_since) >= 3 and not any(e['type'] == 'proved' for e in events_since_proved):
        # Multiple attempts without success
        targets = [e['target'] for e in attempts_since if e['target']]
        if targets:
            current_target = targets[-1]
            key = f"stuck:{current_target}:session"
            if key not in emitted:
                # Session 614: name the ACTUAL blocker (build error / sorry
                # strategy prose), not just the attempt count.
                blocker = _describe_blocker(events, current_target)
                msg = f"[auto] {len(attempts_since)} attempts on {current_target} without a proof"
                if blocker:
                    msg += f" — {blocker}"
                new_events.append({
                    'type': 'stuck',
                    'target': current_target,
                    'message': msg,
                    'key': key,
                })

    return new_events


def detect_difficulty_revisions(events, state):
    """Detect difficulty mismatches from sorry-db + attempt history."""
    emitted = set(state.get('emitted', []))
    new_events = []

    db = load_sorry_db()
    sorrys = {s.get('decl_name', ''): s for s in db.get('sorrys', [])}

    # Find sorrys with multiple failed attempts that are rated easy/trivial
    for name, sorry in sorrys.items():
        if sorry.get('status') == 'done':
            continue

        difficulty = sorry.get('difficulty', '')
        attempts = sorry.get('attempt_history', [])
        failed = [a for a in attempts if a.get('result') == 'fail']

        if difficulty in ('trivial', 'easy') and len(failed) >= 2:
            key = f"difficulty_revision:{name}:{len(failed)}"
            if key not in emitted:
                new_diff = 'medium' if difficulty == 'trivial' else 'hard'
                new_events.append({
                    'type': 'difficulty_revision',
                    'target': name,
                    'message': f"[auto] Rated {difficulty} but {len(failed)} failed attempts across {len(set(a.get('session', 0) for a in failed))} sessions -- suggests {new_diff}",
                    'key': key,
                })

    return new_events


def detect_session_end_calibrations(events, state):
    """End-of-session: calibrate proved sorrys against difficulty ratings."""
    emitted = set(state.get('emitted', []))
    new_events = []

    db = load_sorry_db()
    sorrys = {s.get('decl_name', ''): s for s in db.get('sorrys', [])}

    # Find proved events in this session
    proved_events = [e for e in events if e['type'] == 'proved']
    attempt_events = [e for e in events if e['type'] == 'attempt']

    for pe in proved_events:
        target = pe['target']
        sorry = sorrys.get(target, {})
        difficulty = sorry.get('difficulty', 'unknown')

        # Count attempts for this target in this session
        target_attempts = [a for a in attempt_events if a['target'] == target]

        # Simple calibration heuristics
        if difficulty in ('hard', 'very-hard') and len(target_attempts) == 0:
            key = f"calibration:{target}:easier"
            if key not in emitted:
                new_events.append({
                    'type': 'calibration',
                    'target': target,
                    'message': f"[auto] Rated {difficulty} but proved with no recorded failed attempts -- may be easier than rated",
                    'key': key,
                })

    return new_events


def detect_discoveries(events, state):
    """Detect discovery events: proved sorry referenced by many strategies."""
    emitted = set(state.get('emitted', []))
    new_events = []

    db = load_sorry_db()
    sorrys = db.get('sorrys', [])

    # Find targets proved this session
    proved_targets = {e['target'] for e in events if e['type'] == 'proved'}

    for target in proved_targets:
        # Count how many other sorrys reference this target in their strategy
        ref_count = 0
        for s in sorrys:
            if s.get('decl_name') == target:
                continue
            strategy = s.get('strategy', '') + ' '.join(
                a.get('strategy', '') for a in s.get('attempt_history', [])
            )
            if target in strategy:
                ref_count += 1

        # Also check blocks field
        for s in sorrys:
            if target in s.get('blocked_by', []):
                ref_count += 1

        if ref_count >= 3:
            key = f"discovery:{target}:refs{ref_count}"
            if key not in emitted:
                new_events.append({
                    'type': 'discovery',
                    'target': target,
                    'message': f"[auto] Key lemma -- referenced by {ref_count} other sorrys in strategies or blockers",
                    'key': key,
                })

    return new_events


def detect_counterexamples(events, state):
    """Detect `@audit false-statement` tags added since last session (session 269).

    Scans `git diff HEAD~10..HEAD` for newly added `@audit false-statement`
    markers in .lean files — a strong signal that a sorry was reclassified
    from 'blocked' to 'false' with a concrete counterexample embedded.
    """
    emitted = set(state.get('emitted', []))
    new_events = []

    try:
        diff = subprocess.run(
            ['git', 'log', '-p', '--since=4.hours.ago', '--', '*.lean'],
            capture_output=True, text=True, timeout=15,
            cwd=str(PROJECT_ROOT),
        ).stdout
    except Exception:
        return []

    # Match lines like "+  -- @audit false-statement ..."
    for m in re.finditer(r'^\+\s*--\s*@audit\s+false-statement[^\n]*', diff, re.MULTILINE):
        snippet = m.group(0)[:180].lstrip('+ -')
        # Extract nearest surrounding identifier for the target
        ctx_match = re.search(r'^\+.*?(instance|theorem|lemma|def)\s+(\S+)',
                              diff[:m.start()][-2000:], re.MULTILINE)
        target = ctx_match.group(2)[:80] if ctx_match else 'counterexample'
        # Stable digest — builtin hash() is salted per process (PYTHONHASHSEED),
        # which defeated the .auto-emit-state.json dedup across runs.
        key = f"counterexample:{target}:{hashlib.sha1(snippet.encode()).hexdigest()[:8]}"
        if key not in emitted:
            new_events.append({
                'type': 'counterexample',
                'target': target,
                'message': f"[auto] {snippet}",
                'key': key,
            })

    return new_events


def detect_struggle(events, state):
    """Emit `struggle` if 60+ min of attempts/builds without proved events.

    Session 268 had a 40-min parallel-agent phase with no `proved` emits —
    the struggle class captures "we're working hard and it's hard work."
    """
    emitted = set(state.get('emitted', []))
    if not events:
        return []

    proved = [e for e in events if e['type'] == 'proved']
    work_events = [e for e in events
                   if e['type'] in ('attempt', 'strategy', 'lakebuild', 'build')]

    if len(work_events) < 5 or proved:
        return []

    # Parse HH:MM:SS into minutes since session start
    def t(e):
        try:
            h, m, s = e['time'].split(':')
            return int(h) * 60 + int(m) + int(s) / 60
        except Exception:
            return 0

    span = max(t(e) for e in work_events) - min(t(e) for e in work_events)
    if span < 60:
        return []

    key = f"struggle:session:{len(work_events)}"
    if key in emitted:
        return []

    return [{
        'type': 'struggle',
        'target': 'session',
        'message': f"[auto] {len(work_events)} work events over {span:.0f} min with no proved — this is hard",
        'key': key,
    }]


def detect_milestones(events, state):
    """Emit `milestone` if .sorry-db shows a module transitioning to 0 open sorrys.

    Compares current sorry-db against prev snapshot (if present). Any
    module (file path) that went from N>0 open sorrys to 0 is a milestone.
    """
    emitted = set(state.get('emitted', []))
    new_events = []

    db = load_sorry_db()
    prev_path = PROJECT_ROOT / '.proof-kind-summary.prev.json'
    sorry_prev_path = PROJECT_ROOT / '.sorry-db.prev.json'

    # Build per-file open-sorry counts for current db
    by_file_now = {}
    for s in db.get('sorrys', []):
        if s.get('status') == 'open':
            f = s.get('file', 'unknown')
            by_file_now[f] = by_file_now.get(f, 0) + 1

    # Previous snapshot — fall back to JOURNAL archives if needed
    if not sorry_prev_path.is_file():
        return []
    try:
        prev = json.loads(sorry_prev_path.read_text())
    except Exception:
        return []

    by_file_prev = {}
    for s in prev.get('sorrys', []):
        if s.get('status') == 'open':
            f = s.get('file', 'unknown')
            by_file_prev[f] = by_file_prev.get(f, 0) + 1

    for f, n_prev in by_file_prev.items():
        n_now = by_file_now.get(f, 0)
        if n_prev > 0 and n_now == 0:
            key = f"milestone:sorryfree:{f}"
            if key not in emitted:
                new_events.append({
                    'type': 'milestone',
                    'target': f,
                    'message': f"[auto] {f} is now sorry-free ({n_prev} closed this session)",
                    'key': key,
                })

    return new_events


def main():
    parser = argparse.ArgumentParser(description='Auto-emit thinking events')
    parser.add_argument('--dry-run', action='store_true', help='Show what would emit')
    parser.add_argument('--session-end', action='store_true', help='End-of-session calibrations')
    args = parser.parse_args()

    state = load_state()
    events = parse_recent_events()

    if not events:
        if not args.dry_run:
            save_state(state)
        return

    all_new = []

    # Always run these detections
    all_new.extend(detect_auto_pivots(events, state))
    all_new.extend(detect_auto_stuck(events, state))
    all_new.extend(detect_idle_during_work(events, state))
    all_new.extend(detect_difficulty_revisions(events, state))
    all_new.extend(detect_discoveries(events, state))
    # Session 269 additions: counterexample / struggle / milestone detectors
    all_new.extend(detect_counterexamples(events, state))
    all_new.extend(detect_struggle(events, state))
    all_new.extend(detect_milestones(events, state))

    # Session-end only
    if args.session_end:
        all_new.extend(detect_session_end_calibrations(events, state))

    if not all_new:
        if args.dry_run:
            print("  No thinking events to auto-emit")
        return

    print(f"  Auto-emit: {len(all_new)} thinking events detected")

    for event in all_new:
        success = emit_event(event['type'], event['target'], event['message'],
                             dry_run=args.dry_run)
        if success and not args.dry_run:
            state.setdefault('emitted', []).append(event['key'])

    if not args.dry_run:
        # Keep last 200 keys to prevent unbounded growth
        state['emitted'] = state['emitted'][-200:]
        save_state(state)

    print(f"  Done: {len(all_new)} events {'would be ' if args.dry_run else ''}emitted")


if __name__ == '__main__':
    main()

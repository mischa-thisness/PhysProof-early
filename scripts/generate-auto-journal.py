#!/usr/bin/env python3
"""
generate-auto-journal.py — Auto-generate session journals from artifacts.

For autonomous loop mode: produces complete journals from sorry-db diffs,
activity log events, git history, and strategy index — no human input needed.

Sources:
  1. .session-start-sorry-db vs .sorry-db → sorry status changes
  2. JOURNAL/activity.log → proved/stuck/insight/strategy events
  3. git log → files modified, commit messages
  4. .strategy-index.json → proof patterns
  5. scripts/next-target.py → what should happen next

Usage:
  python3 scripts/generate-auto-journal.py --session 188
  python3 scripts/generate-auto-journal.py --session 188 --dry-run
"""

import argparse
import glob
import json
import os
import re
import subprocess
import sys
from datetime import datetime


def load_json(path):
    try:
        with open(path) as f:
            return json.load(f)
    except Exception:
        return {}


def diff_sorry_db(before_path, after_path):
    """Diff two sorry-db snapshots to find status changes."""
    before = load_json(before_path)
    after = load_json(after_path)

    before_sorrys = {s.get('name', ''): s for s in before.get('sorrys', [])}
    after_sorrys = {s.get('name', ''): s for s in after.get('sorrys', [])}

    changes = {'proved': [], 'new_sorry': [], 'status_change': []}

    for name, after_s in after_sorrys.items():
        before_s = before_sorrys.get(name)
        if not before_s:
            if after_s.get('status') != 'done':
                changes['new_sorry'].append(after_s)
            continue
        if before_s.get('status') != 'done' and after_s.get('status') == 'done':
            changes['proved'].append(after_s)
        elif before_s.get('status') != after_s.get('status'):
            changes['status_change'].append({
                'name': name,
                'from': before_s.get('status'),
                'to': after_s.get('status'),
            })

    # Stats
    before_done = sum(1 for s in before.get('sorrys', []) if s.get('status') == 'done')
    after_done = sum(1 for s in after.get('sorrys', []) if s.get('status') == 'done')
    before_open = sum(1 for s in before.get('sorrys', []) if s.get('status') != 'done')
    after_open = sum(1 for s in after.get('sorrys', []) if s.get('status') != 'done')

    changes['stats'] = {
        'before_done': before_done, 'after_done': after_done,
        'before_open': before_open, 'after_open': after_open,
        'net_proved': after_done - before_done,
    }
    return changes


# Contexts that emit meta-system telemetry, not real proof-attempt signal.
# Their payloads are quality complaints / spawn notices / SVG art, and
# embedding them as prose creates the recursive corruption documented in
# META/journal-audit-2026-05-26.md (Bug B).
_NOISE_CONTEXT_PREFIXES = (
    'journal_quality',
    'ots_spawn',
    'emission_compliance',
    'celebration_',
    'heartbeat_',
    'briefing_ingested',
    'pipeline_step',
)


def _is_meaningful_event(event):
    """Return True if event carries real prose signal, not telemetry/SVG."""
    ctx = (event.get('context') or '').strip()
    payload = (event.get('payload') or '').strip()
    if any(ctx.startswith(p) for p in _NOISE_CONTEXT_PREFIXES):
        return False
    if payload.startswith('<svg') or payload.startswith('<?xml'):
        return False
    # Require non-trivial content somewhere — either payload or context
    # must carry at least a few characters of real text.
    if len(payload) + len(ctx) < 5:
        return False
    return True


def _event_display(event, limit=150):
    """Display text for an event in prose. Falls back to context when
    payload is empty (some emit-shell call patterns route the prose
    into the context slot)."""
    payload = (event.get('payload') or '').strip()
    if payload:
        return payload[:limit]
    return (event.get('context') or '').strip()[:limit]


def extract_session_events(activity_path, session_num=None):
    """Extract relevant events from activity.log for this session.

    If session_num is given, only include events after the first
    `session_start | session_<num>` line in the log (Bug D fix:
    bound the activity-log scan to the current session so the Bug D
    fallback for proved events doesn't pull in earlier sessions'
    work).

    F2.2 (META/journal-system-deep-audit-2026-05-27.md): multi-line
    event-aware parsing. The activity log mixes single-line events
    `[HH:MM:SS] type | context | payload` with multi-line emissions
    where the payload itself spans multiple lines (SVG XML, multi-line
    JSON). Before F2.2 this parser line-grepped and missed everything
    after the opener; the result was that downstream consumers truncated
    100-char SVG fragments into prose bullets (Bug C). F2.2 buffers
    continuation lines (those NOT starting with an event-opener) into
    the most recent event's payload, then truncates at [:200] only at
    flush time.
    """
    events = {'proved': [], 'stuck': [], 'insight': [], 'strategy': [],
              'discovery': [], 'attempt': [], 'error': [], 'other': []}

    if not os.path.exists(activity_path):
        return events

    # Two opener forms: short [HH:MM:SS] and ISO [YYYY-MM-DDTHH:MM:SS].
    line_re = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')
    iso_opener_re = re.compile(r'^\[\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}')
    opener_re = re.compile(r'^\[(?:\d{2}:\d{2}:\d{2}|\d{4}-\d{2}-\d{2}T)')

    # If session_num is given, find the first session_start line for it
    # and start ingesting from the next line onward.
    session_started = session_num is None
    if session_num is not None:
        start_re = re.compile(rf'session_start\s*\|\s*session_0*{int(session_num)}\b')

    # F2.2 — accumulate continuation lines into the most recent event.
    NOISE_TYPES = ('vitals', 'context', 'limits', 'inverter',
                   'sysmetrics', 'pipeline_step', 'lakebuild')
    current_event = None    # dict reference into one of the events buckets
    current_bucket = None   # name of the bucket holding current_event
    payload_parts = []      # accumulator for multi-line payloads

    def _flush_current():
        nonlocal current_event, current_bucket, payload_parts
        if current_event is not None and payload_parts:
            joined = '\n'.join(payload_parts).strip()
            # Truncate at the boundary so memory stays bounded but the
            # full event shape is visible to consumers that need to
            # detect SVG / JSON payloads.
            current_event['payload'] = joined[:2000]
        current_event = None
        current_bucket = None
        payload_parts = []

    with open(activity_path) as f:
        for raw_line in f:
            line = raw_line.rstrip('\n')
            if not session_started:
                if start_re.search(line):
                    session_started = True
                continue

            # Is this an event opener?
            if opener_re.match(line):
                # Flush the previous event before starting a new one.
                _flush_current()

                # ISO openers are heartbeat/timestamp lines from some
                # daemons — we don't dispatch them into typed buckets,
                # but the opener still terminates any prior accumulation.
                if iso_opener_re.match(line):
                    continue

                m = line_re.match(line)
                if not m:
                    continue
                time_str, event_type, context, payload = m.groups()

                if event_type in events:
                    bucket = event_type
                elif event_type not in NOISE_TYPES:
                    bucket = 'other'
                else:
                    bucket = None  # noise — drop the event

                if bucket is None:
                    continue

                ev = {
                    'time': time_str,
                    'context': context.strip(),
                    'payload': '',  # filled by _flush_current
                }
                if bucket == 'other':
                    ev['type'] = event_type

                events[bucket].append(ev)
                current_event = ev
                current_bucket = bucket
                payload_parts = [payload.strip()] if payload else []
            else:
                # Continuation line — append to the currently-buffered event.
                if current_event is not None:
                    payload_parts.append(line)
                # Otherwise: orphan line (e.g. JSON fragment left from a
                # broken rotation, or text before any event opener).
                # Drop silently.

        # Final flush
        _flush_current()

    return events


def get_git_context():
    """Get git log and files modified since last session commit."""
    try:
        last_commit = subprocess.run(
            ['git', 'log', '--all', '--oneline',
             '--grep=^session\\|^agent:\\|^chore: session\\|make end',
             '--format=%H', '-1'],
            capture_output=True, text=True, timeout=10
        ).stdout.strip()

        if not last_commit or not re.match(r'^[0-9a-f]{40}$', last_commit):
            return {'log': [], 'files': []}

        log = subprocess.run(
            ['git', 'log', '--oneline', f'{last_commit}..HEAD'],
            capture_output=True, text=True, timeout=10
        ).stdout.strip().split('\n')

        files = subprocess.run(
            ['git', 'diff', '--name-only', f'{last_commit}..HEAD'],
            capture_output=True, text=True, timeout=10
        ).stdout.strip().split('\n')

        return {'log': [l for l in log if l], 'files': [f for f in files if f]}
    except Exception:
        return {'log': [], 'files': []}


def get_next_targets():
    """Get top targets for 'What should happen next' section."""
    try:
        result = subprocess.run(
            ['python3', 'scripts/next-target.py', '--top', '5'],
            capture_output=True, text=True, timeout=30
        )
        return result.stdout.strip() if result.returncode == 0 else ''
    except Exception:
        return ''


def _has_meaningful_work(stats, git, events):
    """F1.1 — Decide whether this cycle has enough work to justify a journal stub.

    A cycle is meaningful if ANY of:
      - At least one net proof landed (`stats['net_proved'] > 0`)
      - At least one non-housekeeping git commit happened in this session window
      - At least one cognitive event fired (proved/insight/discovery/pivot/stuck/
        strategy/calibration with a real context)

    Returns (is_meaningful, reason_str). The reason_str is logged on skip
    so a human running the script by hand sees why nothing was written.
    """
    if stats.get('net_proved', 0) > 0:
        return True, f"net_proved={stats['net_proved']}"

    # Git commits in this session that are not pure-bookkeeping.
    # 2026-06-18: narrowed bare `state` -> `state (sync|update|noise|only)`.
    # The old `state\b` swallowed real commit subjects like "state-space
    # spectral ..." as housekeeping, mis-classifying a substantive iteration as
    # no-work (which suppressed its journal). Erring toward "real" is the safe
    # direction — a wrongly-kept journal is collapsed later by the phantom guard,
    # a wrongly-dropped one is lost.
    housekeeping_re = re.compile(
        r'^(ots autopilot cycle|\.sorry-db|session-loop|chore|state (sync|update|noise|only)|loop iter|.*resync|.*sync)\b',
        re.IGNORECASE,
    )
    real_commits = [
        line for line in git.get('log', [])
        if line and not housekeeping_re.search(line.split(' ', 1)[-1] if ' ' in line else line)
    ]
    if real_commits:
        return True, f"real_commits={len(real_commits)}"

    # Cognitive events — filter to substantive ones only
    cognitive_buckets = ('proved', 'insight', 'discovery', 'strategy',
                         'calibration', 'connection', 'pattern', 'explain',
                         'milestone')
    cog_count = 0
    for bucket in cognitive_buckets:
        for e in events.get(bucket, []):
            ctx = (e.get('context') or '').strip()
            payload = (e.get('payload') or '').strip()
            # Skip machine-emitted heartbeats and celebrations (SVG payloads)
            if ctx.startswith(('heartbeat_', 'celebration_', 'briefing_')):
                continue
            if payload.startswith('<svg') or payload.startswith('{'):
                continue
            # Skip the autogen seed "session NNN starting"
            if re.match(r'^\s*session\s+\d+\s+starting\s*$', payload, re.IGNORECASE):
                continue
            cog_count += 1
    if cog_count > 0:
        return True, f"cognitive_events={cog_count}"

    # Also accept `stuck` events as meaningful — they capture genuine
    # attempted-and-failed work that deserves a journal record. But
    # filter out the housekeeping stuck contexts that fire from the
    # session-end pipeline against the very journal we are about to write.
    stuck_noise = {'journal_quality', 'ots_spawn', 'emission_compliance',
                   'false_statement_detected'}
    real_stuck = [
        e for e in events.get('stuck', [])
        if (e.get('context') or '').strip() not in stuck_noise
    ]
    if real_stuck:
        return True, f"real_stuck={len(real_stuck)}"

    return False, "no_work_signals"


def render_unreviewed_draft(session_num, date_str, events):
    """Observations for an author, never a proof or publication verdict."""
    lines = [f'# Session {session_num} — {date_str}', '',
             '**Unreviewed automatic draft.** Replace this with the authored technical record.', '',
             '## Goal', '', '(Edit with the session\'s actual objective.)', '',
             '## Recorded observations', '',
             'These event messages were reported during the session; they are not independently verified outcomes.']
    for kind, entries in events.items():
        for event in entries:
            if _is_meaningful_event(event):
                lines.append(f'- {kind} / `{event.get("context", "unknown")}`: {_event_display(event, 240)}')
    lines += ['', '## Evidence and uncertainty', '',
              'Author the checked result, its remaining uncertainty and the next decision. Separate source, local check, integrated build, kernel replay and publication evidence.', '',
              '## In plain language', '', '(Edit with a faithful analogy, its confidence and its limits.)', '',
              '## What should happen next', '',
              'Read `docs/SESSION-CONTINUITY.md`. Add the authored capsule with `python3 scripts/session-record.py add --file INPUT.json`, then run '
              f'`python3 scripts/session-record.py check --session {session_num}`. Record future work as explicit decisions; this draft creates none.', '',
              'Auto-generated: yes', '']
    return '\n'.join(lines)


def generate_journal(session_num, dry_run=False, allow_empty=False):
    """Draft observed artifacts; an author supplies the conclusion and capsule."""
    session_id = f'{session_num:03d}'
    date_str = datetime.now().strftime('%Y-%m-%d')
    output_path = f'JOURNAL/session-{session_id}.md'

    if os.path.exists(output_path) and not dry_run:
        print(f"Journal {output_path} already exists — skipping")
        return

    # Gather data — pass session_num so activity-log extraction bounds
    # itself to events after this session's first session_start marker.
    changes = diff_sorry_db('.session-start-sorry-db', '.sorry-db')
    events = extract_session_events('JOURNAL/activity.log', session_num=session_num)
    git = get_git_context()

    stats = changes['stats']
    proved = changes['proved']

    # F1.1 — no-work-no-stub gate. Skip the write entirely if this cycle
    # has zero work signals. Prevents the phantom-cycle stub pollution
    # documented in META/journal-system-deep-audit-2026-05-27.md.
    is_meaningful, reason = _has_meaningful_work(stats, git, events)
    if not is_meaningful and not allow_empty and not dry_run:
        print(f"Auto-journal SKIP {output_path} — no work signals ({reason}). "
              f"Pass --allow-empty to force write.")
        return

    # Build journal sections
    if session_num >= 916:
        content = render_unreviewed_draft(session_num, date_str, events)
        if dry_run:
            print(content)
        else:
            try:
                with open(output_path, 'x') as stream:
                    stream.write(content)
            except FileExistsError:
                print(f'Journal {output_path} now exists — preserving the other author\'s record')
                return
            print(f'Unreviewed draft written to {output_path}; no authored capsule or success inferred')
        return
    next_targets = get_next_targets()
    sections = []
    sections.append(f'# Session {session_id} — {date_str}\n')

    # Goal — pick the first real strategy payload, skipping the autogen
    # "session NNN starting" seed emitted by mark-briefing-ingested.sh.
    # Bug A fix (META/journal-audit-2026-05-26.md): the prior check
    # `'strategy' in str(e)` matched every event because the dict's keys
    # always include "strategy", and the fallback picked stale seeds from
    # earlier sessions whose payload still ended up here on loop resume.
    goal = ''
    goal_filler_re = re.compile(r'^\s*session\s+\d+\s+starting\s*$', re.IGNORECASE)
    for e in events.get('strategy', []):
        payload = (e.get('payload') or '').strip()
        if payload and not goal_filler_re.match(payload):
            goal = payload[:200]
            break
    sections.append(f'## Goal\n\n{goal or "(auto-session — targets selected by next-target.py)"}\n')

    # What we proved — enriched with strategy and attempt history.
    # Bug D fix (META/journal-audit-2026-05-26.md): the sorry-db diff
    # only catches transitions from sorry->done. Theorems landed
    # directly (no prior `sorry` entry) never appear in `changes['proved']`,
    # which is why 21 corrupt stubs all reported "No sorrys proved" while
    # activity.log carried 40 proved events. Fall back to / union with
    # the activity-log proved events whose decl names aren't already
    # listed via the sorry-db diff.
    sections.append('## What we proved\n')
    proved_names = {s.get('decl_name', s.get('name', '')) for s in proved}
    activity_proved = [e for e in events.get('proved', [])
                       if e.get('context') and e['context'] not in proved_names]

    if proved or activity_proved:
        for s in proved:
            name = s.get('decl_name', s.get('name', '?'))
            diff = s.get('difficulty', '?')
            history = s.get('attempt_history', [])
            failed_count = sum(1 for a in history if a.get('result') == 'fail')

            # Strategy from last successful attempt or sorry-db
            strategy_text = ''
            for a in reversed(history):
                if a.get('result') == 'success' and a.get('strategy'):
                    strategy_text = a['strategy'][:120]
                    break
            if not strategy_text:
                strategy_text = s.get('strategy', '')[:120]

            line = f'- `{name}` — PROVED (rated {diff}'
            if failed_count > 0:
                line += f', {failed_count} prior failed attempts'
            line += ')'
            if strategy_text:
                line += f'. {strategy_text}'

            # Note what it unblocks
            blocks = s.get('blocks', [])
            if blocks:
                line += f'. Unblocks: {", ".join(blocks[:3])}'
                if len(blocks) > 3:
                    line += f' (+{len(blocks)-3} more)'
            sections.append(line)

        # Direct-landed theorems (no prior sorry entry) — from activity.log
        for e in activity_proved:
            name = e['context']
            payload = (e.get('payload') or '').strip()
            line = f'- `{name}` — PROVED (direct, no prior sorry)'
            if payload:
                line += f'. {payload[:150]}'
            sections.append(line)
    elif stats['net_proved'] > 0:
        sections.append(f'{stats["net_proved"]} sorrys proved (names not in snapshot diff)')
    else:
        sections.append('No sorrys proved this session.')
    sections.append('')

    # What we advanced — enriched with blocker chains.
    # Bug B fix (META/journal-audit-2026-05-26.md): filter out meta-system
    # telemetry contexts (journal_quality, ots_spawn, etc.) so the
    # quality-checker complaints don't recursively poison the next stub.
    sections.append('## What we advanced but didn\'t complete\n')
    attempts = [a for a in (events.get('attempt', []) + events.get('stuck', []))
                if _is_meaningful_event(a)]
    if attempts:
        if len(attempts) > 10:
            sections.append(f'({len(attempts)} total; first 10 shown)')
        for a in attempts[:10]:
            sections.append(f'- `{a["context"]}`: {_event_display(a, 120)}')
    else:
        sections.append('(no partial progress recorded)')
    sections.append('')

    # What worked — enriched with effectiveness data
    sections.append('## What worked / what didn\'t\n')
    if proved:
        if len(proved) > 5:
            sections.append(f'({len(proved)} total; first 5 shown)')
        for s in proved[:5]:
            history = s.get('attempt_history', [])
            last = history[-1] if history else {}
            strategy = last.get('strategy', s.get('strategy', ''))
            sessions_tried = len(set(a.get('session', 0) for a in history))
            if sessions_tried > 1:
                sections.append(f'- `{s.get("decl_name", "?")}`: **Worked** after {sessions_tried} sessions — {strategy[:100]}')
            else:
                sections.append(f'- `{s.get("decl_name", "?")}`: **Worked** — {strategy[:100]}')

        # Show what didn't work (failed attempts from this session)
        failed_targets = set()
        for a in events.get('attempt', []):
            target = a.get('context', '')
            if target and target not in {s.get('decl_name', '') for s in proved}:
                failed_targets.add(target)
        for t in list(failed_targets)[:3]:
            sections.append(f'- `{t}`: **Didn\'t work** — attempted but not proved')
    elif [e for e in events.get('insight', []) if _is_meaningful_event(e)]:
        _mi = [e for e in events['insight'] if _is_meaningful_event(e)]
        if len(_mi) > 5:
            sections.append(f'({len(_mi)} total; first 5 shown)')
        for e in _mi[:5]:
            sections.append(f'- {_event_display(e, 100)}')
    else:
        sections.append('(no successful strategies recorded)')
    sections.append('')

    # Proof patterns discovered — enriched with grouped themes.
    # Bug C fix: filter SVG/celebration insight payloads.
    sections.append('## Proof patterns discovered\n')
    discoveries = events.get('discovery', []) + [
        e for e in events.get('insight', [])
        if _is_meaningful_event(e) and 'pattern' in e.get('payload', '').lower()
    ]
    if discoveries:
        # Group by theme keywords
        seen = set()
        if len(discoveries) > 8:
            sections.append(f'({len(discoveries)} total; first 8 shown)')
        for d in discoveries[:8]:
            text = _event_display(d, 150)
            if text and text not in seen:
                seen.add(text)
                sections.append(f'- {text}')
    else:
        sections.append('(no new patterns this session)')
    sections.append('')

    # Difficulty calibration — enriched with actual vs expected
    sections.append('## Difficulty calibration\n')
    if proved:
        for s in proved:
            diff = s.get('difficulty', '?')
            history = s.get('attempt_history', [])
            failed = sum(1 for a in history if a.get('result') == 'fail')
            sessions_tried = len(set(a.get('session', 0) for a in history))

            # Infer actual difficulty
            if failed == 0 and sessions_tried <= 1:
                actual = 'trivial/easy'
            elif failed <= 1:
                actual = 'easy/medium'
            elif failed <= 3:
                actual = 'medium/hard'
            else:
                actual = 'hard/very-hard'

            line = f'- `{s.get("decl_name", "?")}`: rated {diff}'
            if diff in ('hard', 'very-hard') and failed == 0:
                line += f', actually easier (proved with 0 failures)'
            elif diff in ('trivial', 'easy') and failed >= 2:
                line += f', actually harder ({failed} failures across {sessions_tried} sessions)'
            else:
                line += f', consistent ({failed} failures, {sessions_tried} sessions)'
            sections.append(line)
    else:
        sections.append('(no calibration data this session)')
    sections.append('')

    # Literature — note the gap explicitly
    sections.append('## Literature\n')
    if proved:
        sections.append('Literature references for proved theorems (fill manually with WebSearch):')
        if len(proved) > 5:
            sections.append(f'({len(proved)} total; first 5 shown)')
        for s in proved[:5]:
            ref = s.get('reference', '')
            name = s.get('decl_name', '?')
            if ref:
                sections.append(f'- `{name}`: {ref}')
            else:
                sections.append(f'- `{name}`: (needs citation)')
    else:
        sections.append('(no proofs this session — no literature to cite)')
    sections.append('')

    # Formalization insights — cluster by theme.
    # Bug C fix: drop celebration_*/heartbeat_*/SVG payloads — these are
    # dashboard art, not prose insights.
    sections.append('## Formalization insights\n')
    insights = [e for e in events.get('insight', []) if _is_meaningful_event(e)]
    if insights:
        # Try to cluster by target
        by_target = {}
        for i in insights:
            target = i.get('context', 'general')
            text = _event_display(i, 150)
            if text:
                by_target.setdefault(target, []).append(text)

        if len(by_target) > 1:
            for target, texts in by_target.items():
                sections.append(f'**{target}:**')
                for p in texts[:3]:
                    sections.append(f'- {p}')
                sections.append('')
        else:
            if len(insights) > 5:
                sections.append(f'({len(insights)} total; first 5 shown)')
            for i in insights[:5]:
                text = _event_display(i, 150)
                if text:
                    sections.append(f'- {text}')
    else:
        sections.append('(no formalization insights recorded)')
    sections.append('')

    # In plain language — auto-drafted analogy from the session's domain.
    # principle_for() gives a faithful one-line "why" for the domain; tying it
    # to THIS session's specific result is what a human pass refines, so the
    # auto-draft rates its confidence honestly low and names the caveat (per
    # docs/PLAIN-LANGUAGE-PROTOCOL.md — never claim a fidelity it hasn't earned).
    sections.append('## In plain language\n')
    try:
        sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__))))
        from svg_physics_common import pick_domain, principle_for
        rep = proved[0] if proved else None
        if rep is None:
            inss = events.get('insight', []) or events.get('attempt', [])
            if inss:
                rep = {'decl_name': inss[0].get('context', ''),
                       'description': _event_display(inss[0], 150)}
        domain = pick_domain(rep)
        principle = principle_for(domain, rep)
        sections.append(
            f'In everyday terms: {principle}. (Auto-drafted from this session’s '
            f'{domain} work; a human pass refines the metaphor and its confidence.)')
        sections.append('')
        sections.append('Analogy confidence: 50/100')
        sections.append('Breaks down where: machine-drafted from the session’s '
                        'domain keywords — not yet reviewed for fidelity to the '
                        'specific result.')
    except Exception:
        sections.append('In everyday terms: (auto-session — add a plain-language '
                        'analogy for this session’s result.)')
        sections.append('')
        sections.append('Analogy confidence: 30/100')
        sections.append('Breaks down where: placeholder — no analogy drafted yet.')
    sections.append('')

    # How this connects to the mass gap — trace the unblock chain
    sections.append('## How this connects to the mass gap\n')
    if proved:
        blocked_count = sum(len(s.get('blocks', [])) for s in proved)
        sections.append(f'{len(proved)} sorrys proved, unblocking {blocked_count} downstream declarations.')
        # Trace toward milestones
        all_blocks = []
        for s in proved:
            for b in s.get('blocks', []):
                all_blocks.append(b)
        if all_blocks:
            sections.append(f'Unblocked: {", ".join(all_blocks[:8])}')
            if len(all_blocks) > 8:
                sections.append(f'(+{len(all_blocks)-8} more)')
    else:
        # Even without proofs, note infrastructure progress
        if events.get('attempt'):
            targets = set(a['context'] for a in events['attempt'] if a.get('context'))
            sections.append(f'No proofs this session, but {len(targets)} targets attempted: {", ".join(list(targets)[:5])}')
        else:
            sections.append('(no progress toward mass gap this session)')
    sections.append('')

    # What should happen next — enriched with dead ends to avoid
    sections.append('## What should happen next\n')
    if next_targets:
        sections.append(next_targets)
    else:
        sections.append('Run `make targets` to see ranked proof targets.')

    # Add dead ends warning from strategy index
    try:
        idx_path = os.path.join(os.path.dirname(__file__), '..', '.strategy-index.json')
        if os.path.exists(idx_path):
            with open(idx_path) as f:
                idx = json.load(f)
            avoid = [e for e in idx.get('effectiveness', []) if e.get('verdict') == 'AVOID']
            if avoid:
                sections.append('\n**Strategies to AVOID** (from effectiveness index):')
                for a in avoid[:5]:
                    sections.append(f'- {a["strategy"][:80]} (win rate: {a["win_rate"]:.0%}, {a["failures"]} failures)')
    except Exception:
        pass
    sections.append('')

    # Sorry status changes
    sections.append('## Sorry status changes\n')
    sections.append(f'- Open: {stats["before_open"]} -> {stats["after_open"]}')
    sections.append(f'- Done: {stats["before_done"]} -> {stats["after_done"]} (+{stats["net_proved"]})')
    if changes.get('new_sorry'):
        for s in changes['new_sorry']:
            sections.append(f'- `{s.get("name", "?")}`: NEW sorry')
    for c in changes.get('status_change', []):
        sections.append(f'- `{c["name"]}`: {c["from"]} -> {c["to"]}')
    sections.append('')

    # Session audit
    sections.append('## Session audit\n')
    sections.append(f'- Proved: {stats["net_proved"]}')
    sections.append(f'- Open: {stats["after_open"]}')
    sections.append(f'- Done: {stats["after_done"]}')
    sections.append(f'- Files modified: {len(git["files"])}')
    sections.append(f'- Activity events: {sum(len(v) for v in events.values())}')
    sections.append(f'- Auto-generated: yes')
    sections.append('')

    content = '\n'.join(sections)

    if dry_run:
        print(content)
        return

    with open(output_path, 'w') as f:
        f.write(content)
    print(f"Auto-journal written to {output_path} ({len(content)} bytes)")


def main():
    parser = argparse.ArgumentParser(description='Auto-generate session journal from artifacts')
    parser.add_argument('--session', type=int, required=True, help='Session number')
    parser.add_argument('--dry-run', action='store_true', help='Print to stdout instead of writing')
    parser.add_argument('--allow-empty', action='store_true',
                        help='F1.1 — force write even when no work signals are detected '
                             '(default: skip empty cycles to avoid stub pollution)')
    args = parser.parse_args()
    generate_journal(args.session, dry_run=args.dry_run, allow_empty=args.allow_empty)


if __name__ == '__main__':
    main()

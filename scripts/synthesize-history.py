#!/usr/bin/env python3
"""synthesize-history.py -- Structured synthesis of PhysProof journal history.

Replaces the raw single-journal dump in the session briefing with a
prioritized, deduplicated synthesis of ALL journal history + activity log.

Called by start-session.sh. Output goes to stdout for capture into
.session-briefing.md.

Usage:
  python3 scripts/synthesize-history.py                    # full synthesis
  python3 scripts/synthesize-history.py --no-archive       # skip full journal archive
  python3 scripts/synthesize-history.py --recent 3         # last 3 sessions for recent context
"""

import argparse
import glob
import os
import re
import sys
from dataclasses import dataclass

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from journal_utils import extract_next_steps  # noqa: E402


# ── Data structures ──────────────────────────────────────────────────────

@dataclass
class Journal:
    session_id: int
    date: str
    raw_content: str
    sections: dict  # logical_name -> content


@dataclass
class LogEntry:
    timestamp: str
    event_type: str
    target: str
    message: str


# ── Constants ────────────────────────────────────────────────────────────

# Map logical section names to heading variants found across 63 sessions
HEADING_VARIANTS = {
    'Goal': ['Goal', 'Goals'],
    'What we proved': ['What we proved', 'What I proved', 'What we did', 'Progress'],
    "What we advanced": ["What we advanced but didn't complete", 'What I advanced', 'In progress'],
    'Sorry status changes': ['Sorry status changes', 'Sorry status'],
    'What should happen next': ['What should happen next', 'Next session should', 'Next session'],
    "What worked": ["What worked / what didn't", 'What worked', "What didn't work"],
    'What I learned': ['What I learned', 'Lessons'],
    'Proof patterns discovered': ['Proof patterns discovered', 'Proof patterns'],
    'Mathlib lemmas discovered': ['Mathlib lemmas discovered', 'Mathlib lemmas'],
    'Error patterns': ['Error patterns'],
    'Difficulty calibration': ['Difficulty calibration'],
    'Literature': ['Literature', 'References', 'Citations'],
    'Formalization insights': ['Formalization insights', 'Formalization vs. textbook', 'Formalization vs textbook',
                               'What was strange', 'The strange thing we learned', 'The strange thing we learned today',
                               'It from Bit'],
    'Open questions': ['Open questions'],
    'Axiom health': ['Axiom health'],
    'Hypothesis annotations': ['Hypothesis annotations'],
    'Files modified': ['Files modified'],
    'Mass gap': ['How this connects to the mass gap'],
    'Session audit': ['Session audit', 'Session audit (23 dimensions)', 'Session audit (22 dimensions)',
                      'Session audit (17 dimensions)', 'Session audit (14 dimensions)',
                      'Session audit (13 dimensions)', 'Integrity'],
    'Activity log highlights': ['Activity log highlights'],
}

# Sections to include in "recent session context"
RECENT_SECTIONS = [
    'Goal',
    'What we proved',
    'What worked',
    'Formalization insights',
    'What should happen next',
    'Sorry status changes',
]

# Event types to include in activity log highlights
HIGHLIGHT_TYPES = {
    'proved', 'proof_complete', 'proof_done',
    'stuck', 'pivot', 'discovery', 'counterexample',
    'axiom_alarm', 'pattern', 'milestone',
    'difficulty_revision', 'translation', 'dependency',
}

# All known event types (for filtering garbage lines)
VALID_EVENT_TYPES = {
    'session_start', 'session_end', 'strategy', 'attempt', 'code',
    'error', 'insight', 'proved', 'stuck', 'build', 'milestone',
    'note', 'proof_complete', 'proof_done', 'proof_progress', 'proof_attempt',
    'pivot', 'discovery', 'counterexample', 'axiom_alarm', 'pattern',
    'difficulty_revision', 'translation', 'dependency',
    'context', 'limits', 'sysmetrics',
    'v2:sorry_start', 'v2:session_start', 'v2:tactic_attempt', 'v2:session_narrative',
    'hypothesis',
}

# Display order for highlight event types
HIGHLIGHT_ORDER = [
    'proved', 'proof_complete', 'proof_done',
    'milestone',
    'stuck',
    'pivot',
    'discovery',
    'counterexample',
    'axiom_alarm',
    'pattern',
    'translation',
    'dependency',
    'difficulty_revision',
]

LINE_RE = re.compile(r'^\[(\d{2}:\d{2}:\d{2})\]\s+(\S+)\s*\|\s*(.*?)\s*\|\s*(.*)')


# ── Parsing ──────────────────────────────────────────────────────────────

def extract_section(content, heading):
    """Extract content under a ## heading, tolerating parenthetical suffixes."""
    pattern = r'^## ' + re.escape(heading) + r'[^\n]*\n(.+?)(?=\n## |\Z)'
    m = re.search(pattern, content, re.MULTILINE | re.DOTALL)
    return m.group(1).strip() if m else ''


def extract_section_multi(content, logical_name):
    """Try multiple heading variants for a logical section."""
    if logical_name == 'What should happen next':
        # One vocabulary with CLAUDE.md's Next Priority and the carry-forward
        # (journal_utils.NEXT_STEP_HEADINGS); the prefix match below would
        # also take "## Next-generation ..." for a bare "Next".
        found = extract_next_steps(content)
        return found[1] if found else ''
    variants = HEADING_VARIANTS.get(logical_name, [logical_name])
    for variant in variants:
        result = extract_section(content, variant)
        if result:
            return result
    return ''


def parse_journals(journal_dir):
    """Parse all session journals, return sorted by session_id."""
    journals = []
    for path in sorted(glob.glob(os.path.join(journal_dir, 'session-*.md'))):
        try:
            with open(path, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        # Extract session ID
        m = re.search(r'session-(\d+)', os.path.basename(path))
        if not m:
            continue
        sid = int(m.group(1))

        # Extract date from header
        dm = re.search(r'(\d{4}-\d{2}-\d{2})', content[:200])
        date = dm.group(1) if dm else ''

        # Extract all logical sections
        sections = {}
        for logical_name in HEADING_VARIANTS:
            text = extract_section_multi(content, logical_name)
            if text:
                sections[logical_name] = text

        journals.append(Journal(
            session_id=sid,
            date=date,
            raw_content=content,
            sections=sections,
        ))

    journals.sort(key=lambda j: j.session_id)
    return journals


def parse_activity_log(log_path):
    """Parse activity log, handling multiline entries and filtering noise."""
    if not os.path.isfile(log_path):
        print('  (activity log not found)', file=sys.stderr)
        return []

    entries = []
    current = None

    try:
        with open(log_path, encoding='utf-8', errors='replace') as f:
            for line in f:
                m = LINE_RE.match(line)
                if m:
                    if current:
                        entries.append(current)
                    ts, etype, target, msg = m.groups()
                    if etype == 'sysmetrics' or etype not in VALID_EVENT_TYPES:
                        current = None
                        continue
                    current = LogEntry(ts, etype, target.strip(), msg.strip())
                else:
                    # Continuation line
                    if current and line.strip():
                        current.message += ' ' + line.strip()
    except OSError:
        print('  (activity log read error)', file=sys.stderr)
        return []

    if current:
        entries.append(current)
    return entries


# ── Deduplication ────────────────────────────────────────────────────────

def deduplicate_bullets(sections_with_sid):
    """Given list of (session_id, text), extract bullets and deduplicate.

    Keeps the latest session's version of each bullet (by backtick key).
    """
    seen = {}  # normalized_key -> (session_id, original_bullet)
    for sid, text in sections_with_sid:
        for line in text.split('\n'):
            line = line.strip()
            if not (line.startswith('- ') or line.startswith('* ')):
                continue
            # Extract backtick-enclosed key if present
            key_match = re.search(r'`([^`]+)`', line)
            if key_match:
                key = key_match.group(1).lower()
            else:
                key = line[:80].lower()
            # Keep latest version
            if key not in seen or sid > seen[key][0]:
                seen[key] = (sid, line)

    return [v[1] for v in sorted(seen.values(), key=lambda x: -x[0])]


# ── Section generators ───────────────────────────────────────────────────

def section_accumulated_knowledge(journals):
    """Section 1: Proof patterns, Mathlib lemmas, error patterns."""
    out = ['## Accumulated proof knowledge\n']

    # Try the dedicated template sections first
    patterns = [(j.session_id, j.sections['Proof patterns discovered'])
                for j in journals if 'Proof patterns discovered' in j.sections]
    lemmas = [(j.session_id, j.sections['Mathlib lemmas discovered'])
              for j in journals if 'Mathlib lemmas discovered' in j.sections]
    errors = [(j.session_id, j.sections['Error patterns'])
              for j in journals if 'Error patterns' in j.sections]

    if patterns:
        deduped = deduplicate_bullets(patterns)
        out.append('### Proof patterns\n')
        out.append('\n'.join(deduped))
        out.append('')

    if lemmas:
        deduped = deduplicate_bullets(lemmas)
        out.append('### Mathlib lemmas\n')
        out.append('\n'.join(deduped))
        out.append('')

    if errors:
        deduped = deduplicate_bullets(errors)
        out.append('### Error patterns\n')
        out.append('\n'.join(deduped))
        out.append('')

    # Fallback: if no dedicated sections populated, extract from what-worked and learned
    if not patterns and not lemmas and not errors:
        fallback_sections = []
        for j in journals:
            for key in ('What worked', 'What I learned'):
                if key in j.sections:
                    fallback_sections.append((j.session_id, j.sections[key]))

        if fallback_sections:
            out.append('### What worked / what we learned (accumulated)\n')
            # Show last 15 sessions' worth (don't dump everything)
            recent = sorted(fallback_sections, key=lambda x: -x[0])[:15]
            for sid, text in recent:
                out.append(f'**Session {sid:03d}:**')
                # Truncate very long sections
                lines = text.split('\n')
                if len(lines) > 10:
                    out.append('\n'.join(lines[:10]))
                    out.append(f'  _(+{len(lines) - 10} more lines)_')
                else:
                    out.append(text)
                out.append('')
        else:
            out.append('_(No accumulated knowledge sections populated yet.)_\n')

    return '\n'.join(out)


def section_recent_context(journals, n=5):
    """Section 2: Last N sessions with actionable sections only."""
    out = ['## Recent session context\n']

    recent = journals[-n:] if len(journals) >= n else journals
    recent = list(reversed(recent))  # newest first

    for j in recent:
        header = f'### Session {j.session_id:03d}'
        if j.date:
            header += f' — {j.date}'
        out.append(header + '\n')

        has_content = False
        for sec_name in RECENT_SECTIONS:
            if sec_name in j.sections:
                content = j.sections[sec_name]
                # Truncate very long sections
                lines = content.split('\n')
                if len(lines) > 20:
                    content = '\n'.join(lines[:20]) + f'\n_(+{len(lines) - 20} more lines)_'
                out.append(f'**{sec_name}:** {content}\n')
                has_content = True

        if not has_content:
            out.append('_(minimal journal)_\n')

    return '\n'.join(out)


def section_activity_highlights(entries):
    """Section 3: Filtered activity log — reasoning events only."""
    out = ['## Activity log highlights\n']

    # Filter to highlight types
    highlights = [e for e in entries if e.event_type in HIGHLIGHT_TYPES]

    if not highlights:
        out.append('_(No highlight events in activity log.)_\n')
        return '\n'.join(out)

    # Group by type
    by_type = {}
    for e in highlights:
        # Merge proved variants
        etype = e.event_type
        if etype in ('proof_complete', 'proof_done'):
            etype = 'proved'
        by_type.setdefault(etype, []).append(e)

    # Output in defined order
    for etype in HIGHLIGHT_ORDER:
        if etype in ('proof_complete', 'proof_done'):
            continue  # merged into 'proved'
        if etype not in by_type:
            continue
        events = by_type[etype]
        label = etype.replace('_', ' ').title()
        out.append(f'### {label} ({len(events)} events)\n')
        for e in events:
            msg = e.message[:200] + '...' if len(e.message) > 200 else e.message
            target = f' **{e.target}**:' if e.target else ''
            out.append(f'- `[{e.timestamp}]`{target} {msg}')
        out.append('')

    return '\n'.join(out)


def section_difficulty_calibrations(journals):
    """Section 4: Difficulty calibration data across all sessions."""
    out = ['## Difficulty calibrations\n']

    cals = [(j.session_id, j.sections['Difficulty calibration'])
            for j in journals if 'Difficulty calibration' in j.sections]

    if not cals:
        out.append('_(No difficulty calibrations recorded yet.)_\n')
        return '\n'.join(out)

    deduped = deduplicate_bullets(cals)
    out.append('\n'.join(deduped))
    out.append('')
    return '\n'.join(out)


def section_open_questions(journals):
    """Section 5: Open questions with resolution checking."""
    out = ['## Open questions\n']

    questions = [(j.session_id, j.sections['Open questions'])
                 for j in journals if 'Open questions' in j.sections]

    if not questions:
        out.append('_(No open questions recorded yet.)_\n')
        return '\n'.join(out)

    # Build set of resolved targets from sorry status changes
    resolved = set()
    for j in journals:
        status = j.sections.get('Sorry status changes', '')
        for m in re.finditer(r'`([^`]+)`.*(?:\*\*done\*\*|→\s*done)', status):
            resolved.add(m.group(1).lower())

    for sid, text in sorted(questions, key=lambda x: -x[0]):
        out.append(f'**Session {sid:03d}:**')
        for line in text.split('\n'):
            line = line.strip()
            if not line:
                continue
            # Check if any backtick target in this line was resolved
            targets_in_line = re.findall(r'`([^`]+)`', line)
            is_resolved = any(t.lower() in resolved for t in targets_in_line)
            if is_resolved:
                out.append(f'{line} *(possibly resolved)*')
            else:
                out.append(line)
        out.append('')

    return '\n'.join(out)


def section_full_archive(journals):
    """Section 6: Full journals concatenated, newest first."""
    out = ['## Full journal archive\n']
    out.append(f'_{len(journals)} sessions, newest first._\n')

    for j in reversed(journals):
        out.append('---\n')
        out.append(j.raw_content)
        out.append('')

    return '\n'.join(out)


# ── Main ─────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description='Synthesize PhysProof journal history for session briefing')
    parser.add_argument('--no-archive', action='store_true',
                        help='Skip full journal archive (saves ~70K tokens)')
    parser.add_argument('--recent', type=int, default=20,
                        help='Number of recent sessions for context (default: 20 — bumped from 5 for 1M context)')
    parser.add_argument('--journal-dir', default='JOURNAL',
                        help='Journal directory (default: JOURNAL)')
    parser.add_argument('--activity-log', default='JOURNAL/activity.log',
                        help='Activity log path (default: JOURNAL/activity.log)')
    args = parser.parse_args()

    journals = parse_journals(args.journal_dir)
    log_entries = parse_activity_log(args.activity_log)

    parts = []
    parts.append('# Session History Synthesis\n')
    parts.append(f'_{len(journals)} sessions, {len(log_entries)} activity events._\n')
    # Note: accumulated proof knowledge (patterns, Mathlib lemmas, error patterns)
    # is omitted here — it duplicates CLAUDE.md and memory files.
    parts.append(section_recent_context(journals, args.recent))
    parts.append(section_activity_highlights(log_entries))
    parts.append(section_difficulty_calibrations(journals))
    parts.append(section_open_questions(journals))
    if not args.no_archive:
        parts.append(section_full_archive(journals))

    print('\n'.join(parts))


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""
journal_utils.py — Shared utilities for parsing session journals.

Canonical implementations of proved-count extraction, section parsing,
and sorry-status parsing. All journal consumers should use these instead
of reimplementing regex patterns.

Used by: push-dashboard.sh, end-session.sh, generate-session-svg.py,
         backfill-sorry-from-journals.py
"""

import re


_JOURNAL_NUM_RE = re.compile(r"session-(\d+)(.*)\.md$")


def journal_sort_key(path: str) -> tuple[int, int]:
    """Sort key for JOURNAL/session-*.md paths; the newest sorts last.

    Order by session NUMBER, not by filename: a string sort puts
    `session-905m.md` (a merged line's journal, s905) after `session-905.md`
    and `session-999.md` after `session-1000.md`. At equal number the plain
    `N.md` (this checkout's own session) outranks any suffixed variant
    (`Nm.md`, `N-topic.md`). Use `sorted(..., key=journal_sort_key,
    reverse=True)[0]` for "the latest journal".
    """
    m = _JOURNAL_NUM_RE.search(path)
    if not m:
        return (-1, 0)
    return (int(m.group(1)), 1 if m.group(2) == "" else 0)


def extract_section(content: str, heading: str) -> str:
    """Extract content under a ## heading, tolerating parenthetical suffixes.

    Case-insensitive heading match.
    """
    pattern = r'^##\s+' + re.escape(heading) + r'[^\n]*\n(.*?)(?=\n##\s|\Z)'
    m = re.search(pattern, content, re.MULTILINE | re.DOTALL | re.IGNORECASE)
    return m.group(1).strip() if m else ''


def extract_proved_names(content: str) -> list[str]:
    """Extract names of proved theorems from a journal's Sorry status changes section.

    This is the canonical source for proved counts. Returns a list of
    declaration names that transitioned to 'done'.
    """
    section = extract_section(content, 'Sorry status changes')
    if not section:
        return []

    names = []
    for line in section.split('\n'):
        line = line.strip()
        if not line.startswith('-'):
            continue
        # Must have a done marker
        if not re.search(r'\*\*done\*\*|→\s*done\b', line, re.IGNORECASE):
            continue
        # Extract backtick-quoted name
        nm = re.search(r'`([a-zA-Z_][a-zA-Z0-9_.]*)`', line)
        if nm:
            names.append(nm.group(1))

    return names


def extract_proved_count(content: str) -> int:
    """Count proved theorems from a journal.

    Uses extract_proved_names as the single source of truth.
    Falls back to heuristic patterns only if the canonical section is empty.
    """
    names = extract_proved_names(content)
    if names:
        return len(names)

    # Fallback: check for bulk patterns like "N sorrys eliminated"
    section = extract_section(content, 'Sorry status changes')
    count = 0
    if section:
        for m in re.findall(r'(\d+)\s+sorry(?:s)?\s+eliminated', section):
            count += int(m)
        for m in re.findall(r'(\d+)\s+sorry(?:s)?\s*(?:→|->)\s*0', section):
            count += int(m)

    return count


def extract_goal(content: str) -> str:
    """Extract the goal from a journal (first paragraph of ## Goal section)."""
    section = extract_section(content, 'Goal')
    if not section:
        return ''
    # First non-empty line
    for line in section.split('\n'):
        line = line.strip()
        if line and not line.startswith('('):  # skip placeholder text
            return line[:200]
    return section[:200]

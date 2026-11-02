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


_JOURNAL_NUM_RE = re.compile(r"(?:^|/)session-(\d+)([^/]*)\.md$")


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


# The forward-looking section of a session journal, under one vocabulary.
# JOURNAL/TEMPLATE.md asks for "What should happen next"; the other titles are
# ones real journals used for the same section. CLAUDE.md's Next Priority
# (next_priority.py) and the history synthesis (synthesize-history.py) read
# this tuple. The briefing carry-forward (extract-carryforward.py) keeps its
# own list because it reads journal prose only before session 916 (later next
# steps are continuity decision records); tests/test-next-priority.py checks
# that its list stays inside this one. Before 2026-10-12 the CLAUDE.md
# generator knew only the first, "Next session should" and "Next session". Codex's loop
# journals (s930-s951) wrote "What remains", "What this leaves open", "The
# next question", "Remaining decisions" and "Carry-forward" instead, so after
# s953 the always-loaded section read "(check latest journal)". The rest are
# titles found in the corpus for the same purpose. Titles that mix a record
# with next steps ("Evidence and the next join", "Reproducible handoff",
# "Literature and next decision") stay out on purpose: their opening lines
# are evidence, not a priority. "Open questions" is its own template section.
NEXT_STEP_HEADINGS = (
    "What should happen next",
    "What's next for the next session",
    "What's next",
    "Next session should",
    "Next session notes",
    "Next session priorities",
    "Next session priority",
    "Next session's priorities",
    "Next session's priority",
    "Next session",
    "For the next session",
    "Next steps",
    "Next priorities",
    "Next priority",
    "Next decisions",
    "Next decision",
    "Next",
    "Carry-forward to next session",
    "Carry-forward to next iteration",
    "Carry-forward",
    "Carry forward",
    "What remains open",
    "What remains",
    "What this leaves open",
    "What this run leaves for the next session",
    "The next question",
    "Remaining decisions",
    "Remaining work and next decisions",
)

# Retrospective subsections inside a next-step section. JOURNAL/TEMPLATE.md
# says "Previous predictions" must not be copied into future instructions.
_RETROSPECTIVE_SUBSECTIONS = ("previous predictions",)

# CommonMark-shaped line classes, enough for journal prose. An ATX heading has
# at most three leading spaces, so an indented "# comment" in a code block is
# not one. A fence is a run of three or more backticks or tildes; it closes on
# a run of the same character at least as long, with nothing after it.
_HEADING = re.compile(r'^ {0,3}(#{1,6})[ \t]+(.+?)(?:[ \t]+#+)?[ \t]*$')
_FENCE = re.compile(r'^ {0,3}(`{3,}|~{3,})(.*)$')
_WHOLE_COMMENT = re.compile(r' {0,3}<!--.*?-->\s*')


def _fence_opener(line: str) -> str | None:
    """The opener's indentation plus its run, so a closer can match both."""
    m = _FENCE.match(line)
    if not m or (m[1][0] == '`' and '`' in m[2]):
        return None
    return line[:m.end(1)]


def _fence_closes(line: str, opener: str) -> bool:
    m = _FENCE.match(line)
    run = opener.lstrip(' ')
    return bool(m and m[1][0] == run[0] and len(m[1]) >= len(run)
                and not m[2].strip())


def close_open_fence(text: str) -> str:
    """Append a closing fence if `text` ends inside fenced code.

    An excerpt cut mid-fence would otherwise swallow whatever a consumer
    prints after it (CLAUDE.md appends the decision list). The closer keeps
    the opener's indentation, which a fence inside a list item needs.
    """
    fence = None
    for line in text.split('\n'):
        if fence is None:
            fence = _fence_opener(line)
        elif _fence_closes(line, fence):
            fence = None
    return text if fence is None else text + '\n' + fence


def next_step_heading(title: str) -> str | None:
    """Return the NEXT_STEP_HEADINGS entry that a `##` title names, or None.

    Case-insensitive. A recognised title may carry a qualifier such as
    "(s954)", ": revised" or "— Claude followup", but not more words:
    "Next session should" is not "Next session", and "Next-generation
    lattices" is not "Next".
    """
    text = title.strip().replace('\u2019', "'")
    low = text.lower()
    for heading in sorted(NEXT_STEP_HEADINGS, key=len, reverse=True):
        if not low.startswith(heading.lower()):
            continue
        rest = text[len(heading):]
        if (not rest.strip() or re.match(r'\s*[(\[:\u2014\u2013\u00b7]', rest)
                or re.match(r'\s+-\s', rest)):
            return heading
    return None


def next_step_sections(content: str) -> list[tuple[str, str]]:
    """Every level-2 next-step section as (title, body), in document order.

    A body runs to the next level-1 or level-2 heading. Level-3+ subsections
    stay in it, except retrospective ones ("### Previous predictions"), which
    are dropped with everything under them. Headings in fenced code or HTML
    comments do not open sections, and lines that are wholly a comment, or
    inside a multi-line comment, are dropped. A
    column-0 "## " line inside a fence still ends the body, as the old
    extractors' `\n## ` boundary did, so a quoted heading never reaches
    CLAUDE.md or the briefing's history blocks; the cut excerpt gets a
    closing fence.
    """
    sections: list[tuple[str, str]] = []
    title = None
    body: list[str] = []
    skip_level = None   # level of a retrospective subsection being dropped
    fence = None        # opener run while inside fenced code
    in_comment = False

    def close() -> None:
        if title is not None:
            sections.append((title, close_open_fence('\n'.join(body).strip())))

    for raw in content.split('\n'):
        line = raw.rstrip('\r')
        keep = title is not None and skip_level is None
        if fence is not None:
            if _fence_closes(line, fence):
                fence = None
            elif line.startswith('## '):
                close()
                title, body, skip_level = None, [], None
                continue
            if keep:
                body.append(line)
            continue
        if in_comment:
            in_comment = '-->' not in line
            continue
        opener = _fence_opener(line)
        if opener:
            fence = opener
            if keep:
                body.append(line)
            continue
        if line.lstrip().startswith('<!--') and '-->' not in line.split('<!--', 1)[1]:
            in_comment = True
            continue
        if _WHOLE_COMMENT.fullmatch(line):
            continue
        heading = _HEADING.match(line)
        if heading:
            level = len(heading[1])
            if level <= 2:
                close()
                title = heading[2] if level == 2 and next_step_heading(heading[2]) else None
                body, skip_level = [], None
                continue
            if title is None or (skip_level is not None and level > skip_level):
                continue
            retro = heading[2].strip().lower().startswith(_RETROSPECTIVE_SUBSECTIONS)
            skip_level = level if retro else None
            if retro:
                continue
        if title is not None and skip_level is None:
            body.append(line)
    close()
    return sections


def extract_next_steps(content: str) -> tuple[str, str] | None:
    """The journal's last non-empty next-step section as (title, body).

    Journals are append-only, so a later section (a dated followup) is the
    newer statement of what should happen next.
    """
    found = [s for s in next_step_sections(content) if s[1]]
    return found[-1] if found else None

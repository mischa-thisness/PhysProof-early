#!/usr/bin/env python3
"""next_priority.py — the "Next Priority" block of CLAUDE.md's generated state.

Prints two things, each with its source:

1. What the newest session journal says should happen next: its last section
   whose title is in journal_utils.NEXT_STEP_HEADINGS, cut at whole lines.
2. The open authored decisions recorded for that same session in
   JOURNAL/continuity/. From session 916 those records, not journal prose,
   are the authoritative queue (docs/SESSION-CONTINUITY.md).

Nothing is inferred. If the newest journal has no next-step section, the
output says so and names that journal. It does not fall back to an older
journal, whose priorities a later session may already have settled: s951's
"What remains" asked for the aggregate plaquette sign that s952 then proved.

Called by scripts/update-claude-context.sh. Read-only; never raises.
"""
from __future__ import annotations

import argparse
import importlib.util
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from journal_utils import extract_next_steps, journal_sort_key  # noqa: E402

TEXT_LIMIT = 600        # characters of journal text, cut at whole lines
DECISION_LIMIT = 300    # characters per decision, cut at a word


def newest_journal(root: Path) -> Path | None:
    files = sorted((root / 'JOURNAL').glob('session-*.md'),
                   key=lambda p: journal_sort_key(str(p)), reverse=True)
    return files[0] if files else None


def clip_lines(text: str, limit: int = TEXT_LIMIT) -> str:
    """Keep whole lines up to `limit` characters; the first line always stays."""
    if len(text) <= limit:
        return text
    kept, total = [], 0
    for line in text.split('\n'):
        if total + len(line) > limit and kept:
            kept.append('- …(truncated — see the journal)')
            break
        kept.append(line)
        total += len(line) + 1
    return '\n'.join(kept)


def clip_words(text: str, limit: int = DECISION_LIMIT) -> str:
    text = ' '.join(text.split())
    if len(text) <= limit:
        return text
    return text[:limit].rsplit(' ', 1)[0] + '…'


def open_decisions(root: Path, session: str) -> list[dict] | str:
    """Pending decisions recorded for `session`, or an error message."""
    script = Path(__file__).resolve().parent / 'extract-carryforward.py'
    try:
        spec = importlib.util.spec_from_file_location('extract_carryforward', script)
        carry = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(carry)
        from _session_continuity import build_report
        report = build_report(root)
    except Exception as exc:  # report it; CLAUDE.md regeneration must go on
        return f'{type(exc).__name__}: {exc}'
    return [d for d in carry.pending_decisions(report)
            if str(d.get('session_id', '')) == session]


def render(root: Path) -> str:
    journal = newest_journal(root)
    if journal is None:
        return '(no journals yet)'
    rel = journal.relative_to(root).as_posix()
    m = re.match(r'session-(.+)\.md$', journal.name)
    session = m.group(1) if m else '?'
    out = []

    try:
        found = extract_next_steps(journal.read_text(encoding='utf-8', errors='replace'))
    except OSError as exc:
        found = None
        out.append(f'`{rel}` could not be read ({exc}).')
    if found:
        title, body = found
        out.append(f'From `{rel}` § {title}:')
        out.append('')
        out.append(clip_lines(body))
    elif not out:
        out.append(f'`{rel}`, the newest journal, has no next-step section '
                   '(recognised titles: `NEXT_STEP_HEADINGS` in `scripts/journal_utils.py`).')

    decisions = open_decisions(root, session)
    out.append('')
    if isinstance(decisions, str):
        out.append(f'Continuity records unavailable ({decisions}); '
                   'run `python3 scripts/extract-carryforward.py`.')
    elif decisions:
        out.append(f'Open decisions recorded for session {session} (`JOURNAL/continuity/`):')
        for d in decisions:
            ident = d.get('decision_id') or d.get('id')
            status = ('conflict, recheck the evidence' if d.get('conflict')
                      else d.get('effective_status', d.get('status', 'unknown')))
            out.append(f"- `{ident}` ({status}, {d.get('author', 'unknown author')}): "
                       f"{clip_words(d.get('text', ''))}")
    else:
        out.append(f'No open decision is recorded for session {session} in `JOURNAL/continuity/`.')
    return '\n'.join(out).strip()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split('\n', 1)[0])
    ap.add_argument('--root', default='.', help='repository root (default: cwd)')
    args = ap.parse_args()
    try:
        print(render(Path(args.root).resolve()))
    except Exception as exc:  # never break update-claude-context.sh
        print(f'(check the latest journal: next_priority.py failed with {type(exc).__name__}: {exc})')
    return 0


if __name__ == '__main__':
    sys.exit(main())

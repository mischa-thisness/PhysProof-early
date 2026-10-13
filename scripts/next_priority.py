#!/usr/bin/env python3
"""next_priority.py — the "Next Priority" block of CLAUDE.md's generated state.

Prints two things, each with its source:

1. What the newest session journal says should happen next: its last section
   whose title is in journal_utils.NEXT_STEP_HEADINGS, cut at whole lines and
   labelled as journal prose.
2. The open decisions recorded for that session in JOURNAL/continuity/, and a
   count of those still pending from other sessions. From session 916 these
   records, not journal prose, are the authoritative queue
   (docs/SESSION-CONTINUITY.md).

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
from journal_utils import close_open_fence, extract_next_steps, journal_sort_key  # noqa: E402

TEXT_LIMIT = 600        # characters of journal text, cut at whole lines
DECISION_LIMIT = 300    # characters per decision, cut at a word
DECISIONS_SHOWN = 5     # decisions listed for the newest session
# Continuity warnings that mean some records were not read at all.
INCOMPLETE = ('invalid_record', 'unsafe_directory')


def newest_journal(root: Path) -> Path | None:
    # Key on the file name: the absolute path may itself contain "session-N".
    files = sorted((root / 'JOURNAL').glob('session-*.md'),
                   key=lambda p: journal_sort_key(p.name), reverse=True)
    return files[0] if files else None


def clip_lines(text: str, limit: int = TEXT_LIMIT) -> str:
    """Keep whole lines up to `limit` characters; the first line always stays."""
    if len(text) <= limit:
        return text
    kept, total = [], 0
    for line in text.split('\n'):
        if total + len(line) > limit and kept:
            break
        kept.append(line)
        total += len(line) + 1
    else:
        return text
    return close_open_fence('\n'.join(kept)) + '\n- …(truncated — see the journal)'


def clip_words(text: str, limit: int = DECISION_LIMIT) -> str:
    text = ' '.join(text.split())
    if len(text) <= limit:
        return text
    return text[:limit].rsplit(' ', 1)[0] + '…'


def session_number(session_id) -> int | None:
    m = re.match(r'\s*0*(\d+)', str(session_id))
    return int(m.group(1)) if m else None


def continuity(root: Path):
    """(pending decisions, warnings) from the immutable records, or an error."""
    script = Path(__file__).resolve().parent / 'extract-carryforward.py'
    try:
        spec = importlib.util.spec_from_file_location('extract_carryforward', script)
        carry = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(carry)
        from _session_continuity import build_report
        report = build_report(root)
        return carry.pending_decisions(report), report.get('warnings', [])
    except Exception as exc:  # report it; CLAUDE.md regeneration must go on
        return f'{type(exc).__name__}: {exc}', []


def render(root: Path) -> str:
    journal = newest_journal(root)
    if journal is None:
        return '(no journals yet)'
    rel = journal.relative_to(root).as_posix()
    number, plain = journal_sort_key(journal.name)
    out = []

    try:
        found = extract_next_steps(journal.read_text(encoding='utf-8', errors='replace'))
    except OSError as exc:
        found = None
        out.append(f'`{rel}` could not be read ({exc}).')
    if found:
        title, body = found
        out.append(f'From `{rel}` § {title} (journal prose; the decision records '
                   'below are the tracked queue):')
        out.append('')
        out.append(clip_lines(body))
    elif not out:
        out.append(f'`{rel}`, the newest journal, has no next-step section '
                   '(recognised titles: `NEXT_STEP_HEADINGS` in `scripts/journal_utils.py`).')
    if number >= 0 and not plain:
        out.append(f'(`{rel}` is an auxiliary journal; no plain `session-{number}.md` exists yet.)')

    pending, warnings = continuity(root)
    out.append('')
    if isinstance(pending, str):
        out.append(f'Continuity records unavailable ({pending}); '
                   'run `python3 scripts/extract-carryforward.py`.')
        return '\n'.join(out).strip()

    unread = [w for w in warnings if w.get('code') in INCOMPLETE]
    mine = [d for d in pending if session_number(d.get('session_id')) == number]
    others = [d for d in pending if d not in mine]
    if mine:
        out.append(f'Open decisions recorded for session {number} (`JOURNAL/continuity/`):')
        for d in mine[:DECISIONS_SHOWN]:
            ident = d.get('decision_id') or d.get('id')
            status = ('conflict, recheck the evidence' if d.get('conflict')
                      else d.get('effective_status', d.get('status', 'unknown')))
            sid = str(d.get('session_id', ''))
            where = '' if sid == str(number) else f', session {sid}'
            out.append(f"- `{ident}` ({status}, {d.get('author', 'unknown author')}{where}): "
                       f"{clip_words(d.get('text', ''))}")
        if len(mine) > DECISIONS_SHOWN:
            out.append(f'- …and {len(mine) - DECISIONS_SHOWN} more for session {number}.')
    else:
        qualifier = 'readable ' if unread else ''
        out.append(f'No {qualifier}open decision is recorded for session {number} in `JOURNAL/continuity/`.')
    if others:
        conflicts = sum(1 for d in others if d.get('conflict'))
        note = f', {conflicts} of them in conflict' if conflicts else ''
        out.append(f'{len(others)} decisions from other sessions are still pending{note}; '
                   '`python3 scripts/extract-carryforward.py` lists them.')
    if unread:
        codes = ', '.join(sorted({w['code'] for w in unread}))
        out.append(f'Continuity warning: {len(unread)} record problem(s) ({codes}), '
                   'so these lists may be incomplete.')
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

#!/usr/bin/env python3
"""banner-empty-cycle-stubs.py — F3.1.

Prepend an honest banner to journals that were produced by the autopilot
on empty cycles overnight 2026-05-26 → 2026-05-27. The post-fix autogen
behaved correctly (no Bug A/B/C symptoms) but the journals are still
empty because the *autopilot itself* was cycling on empty — no work was
done in those windows. Per META/journal-system-deep-audit-2026-05-27.md.

Idempotent: skips files that already carry a banner.
"""

import argparse
import re
import sys
from pathlib import Path

BANNER = '''> **Empty autopilot-cycle stub.** This journal was produced by an
> autopilot loop iteration in which no work landed (no commits, no
> proofs, no cognitive events). The autogen ran correctly (post-Bug-A/B/C
> fix) but had nothing to record, so the body is a template skeleton.
>
> The corruption pattern was diagnosed in
> `META/journal-system-deep-audit-2026-05-27.md` (the deep audit); the
> per-cycle stub-pollution is now prevented by the F1.1 no-work-no-stub
> gate in `scripts/generate-auto-journal.py` and the F1.2 counter-tick
> gating in `scripts/session-loop.sh`. Real session content for the
> 2026-05-26 → 2026-05-27 overnight period is in
> `JOURNAL/activity.log` (and its monthly archive) and the git log.
>
> Preserved for numbering continuity per project policy.

'''

EXISTING_BANNER_PATTERNS = [
    re.compile(r'Corrupt auto-generated stub', re.IGNORECASE),
    re.compile(r'Empty autopilot-cycle stub', re.IGNORECASE),
    re.compile(r'Phantom-stub journal', re.IGNORECASE),
    re.compile(r'Missing-journal placeholder', re.IGNORECASE),
]


def has_banner(text):
    return any(p.search(text) for p in EXISTING_BANNER_PATTERNS)


def is_empty_stub(text):
    """Return True if the journal looks like an empty-cycle autogen stub.

    Criteria: contains 'Auto-generated: yes' AND ('No sorrys proved this
    session' OR 'no partial progress recorded')."""
    if 'Auto-generated: yes' not in text:
        return False
    if 'No sorrys proved this session' in text:
        return True
    if '(no partial progress recorded)' in text and '(no successful strategies recorded)' in text:
        return True
    return False


def annotate(path: Path, dry_run=False):
    text = path.read_text(encoding='utf-8')
    if has_banner(text):
        return 'skip-has-banner'
    if not is_empty_stub(text):
        return 'skip-not-empty-stub'

    # Insert the banner after the H1 title line.
    lines = text.split('\n')
    if not lines or not lines[0].startswith('# Session'):
        return 'skip-malformed'

    new_lines = [lines[0], '']
    new_lines.extend(BANNER.rstrip().split('\n'))
    # Skip a trailing blank line if present so we don't double-space
    if len(lines) > 1 and lines[1] == '':
        new_lines.append('')
        new_lines.extend(lines[2:])
    else:
        new_lines.append('')
        new_lines.extend(lines[1:])

    new_text = '\n'.join(new_lines)
    if dry_run:
        return 'would-annotate'
    path.write_text(new_text, encoding='utf-8')
    return 'annotated'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--range', default='499-572',
                    help='session range to annotate (default 499-572)')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    lo, hi = (int(x) for x in args.range.split('-'))
    journal_dir = Path('JOURNAL')

    counts = {}
    for n in range(lo, hi + 1):
        path = journal_dir / f'session-{n:03d}.md'
        if not path.exists():
            counts['missing'] = counts.get('missing', 0) + 1
            continue
        verdict = annotate(path, dry_run=args.dry_run)
        counts[verdict] = counts.get(verdict, 0) + 1
        if verdict in ('annotated', 'would-annotate'):
            print(f'  {verdict}: {path}')

    print(f'\nRange {lo}-{hi}:', ', '.join(f'{v}={c}' for v, c in sorted(counts.items())))
    return 0


if __name__ == '__main__':
    sys.exit(main())

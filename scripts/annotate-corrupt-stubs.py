#!/usr/bin/env python3
"""
annotate-corrupt-stubs.py — Prepend a corruption banner to journals
flagged in META/journal-audit-2026-05-26.md (Option R2).

Mirrors the session-007 phantom-stub banner convention. Each affected
journal gets a brief in-file marker so the dashboard, journal-quality
scanner, and human readers can distinguish "real journal" from "corrupt
auto-generated stub".

Idempotent: skips files that already carry the banner.

Usage:
  python3 scripts/annotate-corrupt-stubs.py             # apply
  python3 scripts/annotate-corrupt-stubs.py --dry-run   # report only
"""

import argparse
import os
import sys

CORRUPT_RANGE = list(range(478, 499))  # 478..498 inclusive
MISSING_RANGE = [471, 472, 473]

BANNER_MARKER = "**Corrupt auto-generated stub.**"

BANNER = """> **Corrupt auto-generated stub.** This journal was produced by a
> broken `scripts/generate-auto-journal.py` (Bugs A+B+C, fixed in
> commit `a022f48de`). The "What we advanced" section recursively
> embedded `journal_quality` complaints, the SVG payloads of
> celebration / heartbeat events bled into prose, and the Goal line
> drifted off-by-N because the strategy-event filter was broken.
>
> Real session content for this period lives in `JOURNAL/activity.log`
> and the git log; do not trust the auto-generated body below.
>
> Preserved for numbering continuity per project policy. Identified
> in the 2026-05-26 journal audit (see
> `META/journal-audit-2026-05-26.md`)."""


def banner_already_present(path):
    if not os.path.exists(path):
        return False
    with open(path) as f:
        head = f.read(2000)
    return BANNER_MARKER in head


def annotate_corrupt(session_num, dry_run):
    path = f'JOURNAL/session-{session_num:03d}.md'
    if not os.path.exists(path):
        return f'  {session_num}: SKIP (file does not exist)'
    if banner_already_present(path):
        return f'  {session_num}: skip (banner already present)'
    with open(path) as f:
        body = f.read()
    # Insert banner after the H1 line, before the rest.
    lines = body.split('\n', 1)
    if len(lines) < 2 or not lines[0].startswith('# '):
        return f'  {session_num}: SKIP (no H1 header)'
    new_body = f'{lines[0]}\n\n{BANNER}\n\n{lines[1]}'
    if dry_run:
        return f'  {session_num}: would add banner ({len(new_body) - len(body)} bytes)'
    with open(path, 'w') as f:
        f.write(new_body)
    return f'  {session_num}: BANNER ADDED'


def annotate_missing(session_num, dry_run):
    """For genuinely missing journals: create a small placeholder file
    documenting the gap (so the journal sequence is gap-free)."""
    path = f'JOURNAL/session-{session_num:03d}.md'
    if os.path.exists(path):
        return f'  {session_num}: skip (file exists — not missing)'
    placeholder = f"""# Session {session_num:03d} — missing journal

> **Missing journal placeholder.** No `session-{session_num:03d}.md` was
> ever written. Most likely cause (per
> `META/journal-audit-2026-05-26.md` § Bug E): the autonomous loop
> yielded between iterations without invoking the journal generator,
> or the phantom-session-guard reused this session number while the
> counter advanced elsewhere.
>
> Real activity for this period (if any) is in `JOURNAL/activity.log`
> and the git log. Preserved as an in-tree placeholder so the session
> sequence is gap-free and downstream tooling does not crash on the
> missing file.
"""
    if dry_run:
        return f'  {session_num}: would create placeholder ({len(placeholder)} bytes)'
    with open(path, 'w') as f:
        f.write(placeholder)
    return f'  {session_num}: PLACEHOLDER CREATED'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    print(f'Annotating {len(CORRUPT_RANGE)} corrupt stubs + '
          f'{len(MISSING_RANGE)} missing placeholders.')
    if args.dry_run:
        print('(dry-run mode — no files will be modified)\n')
    else:
        print()

    print('Corrupt stubs (478-498):')
    for n in CORRUPT_RANGE:
        print(annotate_corrupt(n, args.dry_run))
    print()
    print('Missing placeholders (471-473):')
    for n in MISSING_RANGE:
        print(annotate_missing(n, args.dry_run))


if __name__ == '__main__':
    main()

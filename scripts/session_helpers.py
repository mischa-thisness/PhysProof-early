#!/usr/bin/env python3
"""
session_helpers.py — Extracted inline Python from start-session.sh and end-session.sh.

Each function was previously an embedded python3 -c block inside a shell heredoc.
Now testable standalone, callable via CLI subcommands.

Usage:
  python3 scripts/session_helpers.py file-index          # Lean file index table
  python3 scripts/session_helpers.py batch-targets        # Easy/trivial sorrys grouped by file
  python3 scripts/session_helpers.py codebase-audit       # Sorry breakdown + files by sorry count
  python3 scripts/session_helpers.py validate-journal F   # Check journal completeness
  python3 scripts/session_helpers.py session-recap \\
    --new-proofs N --done D --total T                     # Rich session recap for emit
"""

from pathlib import Path
import argparse
import subprocess
import glob
import json
import os
import re
import sys


# ── File index (from start-session.sh L436-483) ─────────────────────

def file_index():
    """Generate compact Lean file index with line counts and sorry counts."""
    files = sorted(glob.glob('PhysProof/**/*.lean', recursive=True))
    if not files:
        print('FATAL: No .lean files found in PhysProof/', file=sys.stderr)
        return

    sorry_by_file = {}
    try:
        with open('.sorry-db') as f:
            db = json.load(f)
        for s in db.get('sorrys', []):
            if s.get('status') != 'done':
                fpath = s.get('file', '')
                sorry_by_file[fpath] = sorry_by_file.get(fpath, 0) + s.get('sorry_count', 1)
    except Exception:
        pass

    total_bytes = 0
    total_lines = 0
    rows = []
    for f in files:
        try:
            with open(f, encoding='utf-8', errors='replace') as fh:
                content = fh.read()
            nbytes = len(content)
            nlines = content.count('\n') + 1
            total_bytes += nbytes
            total_lines += nlines
            sorrys = sorry_by_file.get(f, 0)
            rows.append((f, nlines, sorrys))
        except OSError:
            rows.append((f, 0, 0))

    print(f'## Lean file index ({len(files)} files, {total_bytes // 1024}KB, ~{total_lines} lines)')
    print()
    print('Use `Read`, `Grep`, `Glob` to access file contents on demand.')
    print()
    print('| File | Lines | Open sorrys |')
    print('|------|------:|------------:|')
    for f, nlines, sorrys in rows:
        sorry_col = str(sorrys) if sorrys > 0 else ''
        print(f'| `{f}` | {nlines} | {sorry_col} |')

    print(f'\n_Index complete: {len(files)} files, {total_bytes:,} bytes total._', file=sys.stderr)


# ── Batch targets (from start-session.sh L527-555) ──────────────────

def batch_targets():
    """List easy/trivial sorrys grouped by file for batch proving."""
    try:
        with open('.sorry-db') as f:
            db = json.load(f)
        sorrys = db.get('sorrys', [])
        easy = [s for s in sorrys
                if s.get('status') != 'done'
                and s.get('difficulty') in ('trivial', 'easy')]
        if not easy:
            print('No trivial/easy sorrys remaining.')
            return

        by_file = {}
        for s in easy:
            basename = os.path.basename(s.get('file', ''))
            by_file.setdefault(basename, []).append(s)
        clusters = sorted(by_file.items(), key=lambda x: -len(x[1]))
        print(f'{len(easy)} easy/trivial sorrys across {len(clusters)} files:')
        print()
        print('| File | Line | Sorry | Difficulty |')
        print('|------|------|-------|------------|')
        for fname, group in clusters:
            for s in sorted(group, key=lambda x: x.get('line', 0)):
                decl = s.get('decl_name', s.get('name', '?'))
                print(f'| `{fname}` | {s.get("line", "?")} | {decl} | {s.get("difficulty", "?")} |')
    except Exception as e:
        print(f'(batch target generation failed: {e})')


# ── Codebase audit (from start-session.sh L559-602) ─────────────────

def codebase_audit():
    """Sorry breakdown by difficulty + files by sorry count."""
    try:
        with open('.sorry-db') as f:
            db = json.load(f)
        sorrys = db.get('sorrys', [])
        open_s = [s for s in sorrys if s.get('status') != 'done']

        def_sorrys = [s for s in open_s if s.get('kind') in ('def', 'structure', 'class', 'instance')]
        thm_sorrys = [s for s in open_s if s.get('kind') in ('theorem', 'lemma')]

        by_diff = {}
        for s in open_s:
            d = s.get('difficulty', 'unknown')
            by_diff[d] = by_diff.get(d, 0) + 1

        by_file = {}
        for s in open_s:
            f = os.path.basename(s.get('file', ''))
            by_file[f] = by_file.get(f, 0) + s.get('sorry_count', 1)
        top_files = sorted(by_file.items(), key=lambda x: -x[1])

        print('### Sorry breakdown')
        print()
        print('| Difficulty | Count |')
        print('|-----------|-------|')
        for d in ['trivial', 'easy', 'medium', 'hard', 'very-hard', 'unknown']:
            if d in by_diff:
                print(f'| {d} | {by_diff[d]} |')
        print()
        print(f'Definition/instance sorrys (cascade risk): {len(def_sorrys)}')
        print(f'Theorem/lemma sorrys: {len(thm_sorrys)}')
        print()
        print('### Files by open sorry tokens')
        print()
        for f, c in top_files:
            print(f'- `{f}`: {c} tokens')
    except Exception as e:
        print(f'(audit generation failed: {e})')


# ── Journal validation (from end-session.sh L426-517) ────────────────

REQUIRED_SECTIONS = [
    'Goal',
    'What we proved',
    'What we advanced',
    'What worked',
    'Proof patterns discovered',
    'Difficulty calibration',
    'Literature',
    'Formalization insights',
    'In plain language',
    'How this connects to the mass gap',
    'What should happen next',
    'Sorry status changes',
    'Session audit',
]

SECTION_VARIANTS = {
    'What we proved': ['What I proved', 'Progress'],
    'What we advanced': ["What we advanced but didn", 'What I advanced'],
    'Session audit': ['Session audit (23 dimensions)', 'Session audit (22 dimensions)',
                      'Session audit (17 dimensions)', 'Session audit (14 dimensions)',
                      'Session audit (13 dimensions)', 'Integrity'],
    'What should happen next': ['Next session should', 'Next session'],
    'What worked': ["What worked / what didn't", "What didn't work"],
    'Sorry status changes': ['Sorry status'],
    'Literature': ['References', 'Citations'],
    'Formalization insights': ['What was strange', 'What was strange or interesting',
                               'The strange thing', 'What was interesting', 'It from Bit',
                               'Formalization vs. textbook', 'Formalization vs textbook',
                               'Formalization versus textbook', 'Lean vs textbook'],
}

PLACEHOLDER_PATTERNS = [
    r'\(Auto-generated from session artifacts',
    r'\(Review agent transcripts',
    r'\(Partial progress with SPECIFIC blockers',
    r'\(Approaches that succeeded vs failed',
    r'\(Name the pattern, state when',
    r'\(Expected vs actual',
    r'\(Citations for each theorem',
    r'\(What did formalization reveal',
    r'\(How does today.s work pull',
    r'\(Edit with the session.s actual objective',
    r'\(What does Lean force',
    r'\(What was surprising, counterintuitive',
    r'\(Every proof builds toward',
    r'\(Compare expected difficulty',
    r'\(Extract reusable patterns',
    r'\(Include rejected alternatives',
]


def validate_journal(filepath):
    """Share the real content gate; optional sections do not create defects."""
    import importlib.util
    script = Path(__file__).with_name('journal-quality.py')
    spec = importlib.util.spec_from_file_location('journal_diagnostics', script)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    issues = module.content_diagnostics(filepath)
    for issue in issues:
        print(issue)
    if not issues:
        print('COMPLETE — mechanical content checks passed; author remains responsible for claims')
    return not issues


def continuity_check(session, phase, root=None):
    """Shared lifecycle check; reads records and never authors a verdict.

    Startup carries unresolved previous-session diagnostics forward without
    blocking new research. Closeout fails before publication on missing authored
    capsules (916+) or genuine content/evidence defects.
    """
    root = Path(root) if root is not None else Path(__file__).resolve().parents[1]
    session = int(session)
    checked_session = max(0, session - 1) if phase == 'open' else session
    if phase == 'close' and not validate_journal(root / 'JOURNAL' / f'session-{session:03d}.md'):
        print('Editorial closeout incomplete: repair the named journal defects; research is not classified as stuck.')
        return 1
    command = [sys.executable, str(root / 'scripts/session-record.py'), 'check', '--session', str(checked_session)]
    try:
        result = subprocess.run(command, cwd=root, capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired) as exc:
        print(f'Continuity check unavailable: {exc}')
        return 0 if phase == 'open' else 1
    print(result.stdout.strip())
    if result.stderr.strip():
        print(result.stderr.strip())
    if phase == 'open':
        print('Read docs/SESSION-CONTINUITY.md; carry prior decisions and evidence forward. Author this session\'s capsule before closeout.')
        return 0
    if result.returncode:
        print('Editorial closeout incomplete: author or repair the capsule/evidence; no completion receipt created.')
    return 0 if result.returncode == 0 else 1


# ── Session recap (from end-session.sh L698-732) ─────────────────────

def session_recap(new_proofs, done, total):
    """Generate rich session recap message for live feed emission."""
    sys.path.insert(0, os.path.join(os.getcwd(), 'scripts'))
    try:
        from journal_utils import extract_proved_names, extract_goal, journal_sort_key
    except ImportError:
        print(f'{new_proofs} proved. {total} open, {done} done')
        return

    journals = sorted(glob.glob('JOURNAL/session-*.md'), key=journal_sort_key, reverse=True)
    proved_names = []
    goal = ''
    if journals:
        with open(journals[0]) as f:
            content = f.read()
        proved_names = extract_proved_names(content)
        goal = extract_goal(content)

    parts = []
    if new_proofs > 0:
        parts.append(f'{new_proofs} proved')
        if proved_names:
            named = proved_names[:5]
            parts.append(': ' + ', '.join(named))
            if len(proved_names) > 5:
                parts.append(f' (+{len(proved_names) - 5} more)')
    elif goal:
        parts.append(goal)
    else:
        parts.append('session complete')

    parts.append(f'. {total} open, {done} done')
    print(''.join(parts)[:500])


# ── CLI ──────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description='Session helper functions')
    sub = parser.add_subparsers(dest='command')

    sub.add_parser('file-index', help='Lean file index table')
    sub.add_parser('batch-targets', help='Easy/trivial sorrys by file')
    sub.add_parser('codebase-audit', help='Sorry breakdown + files by count')

    vj = sub.add_parser('validate-journal', help='Check journal completeness')
    vj.add_argument('filepath', help='Path to journal file')

    cc = sub.add_parser('continuity-check', help='Read prior records at open; require authored records at close')
    cc.add_argument('--session', type=int, required=True)
    cc.add_argument('--phase', choices=['open', 'close'], required=True)

    sr = sub.add_parser('session-recap', help='Rich session recap for emit')
    sr.add_argument('--new-proofs', type=int, required=True)
    sr.add_argument('--done', type=int, required=True)
    sr.add_argument('--total', type=int, required=True)

    args = parser.parse_args()

    if args.command == 'file-index':
        file_index()
    elif args.command == 'batch-targets':
        batch_targets()
    elif args.command == 'codebase-audit':
        codebase_audit()
    elif args.command == 'validate-journal':
        raise SystemExit(0 if validate_journal(args.filepath) else 1)
    elif args.command == 'continuity-check':
        raise SystemExit(continuity_check(args.session, args.phase))
    elif args.command == 'session-recap':
        session_recap(args.new_proofs, args.done, args.total)
    else:
        parser.print_help()


if __name__ == '__main__':
    main()

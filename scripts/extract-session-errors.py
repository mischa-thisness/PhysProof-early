#!/usr/bin/env python3
"""
extract-session-errors.py — Populate sorry-db metadata from build logs and journals

Parses build output (.last-build-output) and session journals to extract:
  - known_elaborator_errors: Lean error messages mapped to specific sorrys
  - missing_typeclasses: 'failed to synthesize' errors near sorry locations
  - required_mathlib_imports: import-related errors and discovered Mathlib deps

Also mines journals for structural blockers:
  - "blocked by X" / "needs Mathlib Y" / "false statement" patterns

Run after sorry-scan in make end, or standalone to backfill metadata.

Usage:
  python3 scripts/extract-session-errors.py                  # dry-run: show what would change
  python3 scripts/extract-session-errors.py --apply           # apply updates to .sorry-db
  python3 scripts/extract-session-errors.py --from-journals   # also mine journals for blockers
  python3 scripts/extract-session-errors.py --summary         # one-line for briefing
"""

import argparse
import fcntl
import glob
import json
import os
import re
import sys
from collections import defaultdict


def load_db():
    with open('.sorry-db') as f:
        return json.load(f)


def save_db(db):
    import tempfile
    with tempfile.NamedTemporaryFile('w', dir='.', suffix='.sorry-db.tmp', delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, '.sorry-db')


# ── Build log parsing ────────────────────────────────────────────────────

# Lean error line format: PhysProof/Foo/Bar.lean:123:45: error: <message>
ERROR_RE = re.compile(
    r'^(PhysProof/\S+\.lean):(\d+):\d+:\s*error:\s*(.+)',
    re.MULTILINE
)

# Multi-line error: continues until next file:line or blank line
MULTILINE_ERROR_RE = re.compile(
    r'(PhysProof/\S+\.lean):(\d+):\d+:\s*error:\s*((?:.*\n?)*?)(?=\n\S+\.lean:\d+|\n\n|\Z)',
    re.MULTILINE
)

# Specific error type patterns
TYPECLASS_RE = re.compile(r'failed to synthesize\s+(.+?)(?:\n|$)', re.IGNORECASE)
UNKNOWN_ID_RE = re.compile(r"unknown identifier '([^']+)'", re.IGNORECASE)
TYPE_MISMATCH_RE = re.compile(r'type mismatch\b', re.IGNORECASE)
APP_TYPE_MISMATCH_RE = re.compile(r'application type mismatch\b', re.IGNORECASE)


def parse_build_errors(log_path='.last-build-output'):
    """Parse build log for errors, grouped by file:line."""
    if not os.path.isfile(log_path):
        return {}

    try:
        with open(log_path, encoding='utf-8', errors='replace') as f:
            content = f.read()
    except OSError:
        return {}

    errors_by_file = defaultdict(list)  # (filepath, line) -> [error_info]

    for m in MULTILINE_ERROR_RE.finditer(content):
        filepath = m.group(1)
        line_num = int(m.group(2))
        error_msg = m.group(3).strip()

        # Truncate very long error messages
        if len(error_msg) > 500:
            error_msg = error_msg[:500] + '...'

        info = {
            'file': filepath,
            'line': line_num,
            'message': error_msg,
            'type': classify_error(error_msg),
        }

        # Extract specific details
        tc_match = TYPECLASS_RE.search(error_msg)
        if tc_match:
            info['typeclass'] = tc_match.group(1).strip()[:200]

        uid_match = UNKNOWN_ID_RE.search(error_msg)
        if uid_match:
            info['unknown_id'] = uid_match.group(1)

        errors_by_file[(filepath, line_num)].append(info)

    return errors_by_file


def classify_error(msg):
    """Classify an error message into a category."""
    msg_lower = msg.lower()
    if 'failed to synthesize' in msg_lower:
        return 'typeclass'
    if 'unknown identifier' in msg_lower:
        return 'unknown_id'
    if 'application type mismatch' in msg_lower:
        return 'app_type_mismatch'
    if 'type mismatch' in msg_lower:
        return 'type_mismatch'
    if 'function expected' in msg_lower:
        return 'function_expected'
    if 'declaration uses \'sorry\'' in msg_lower:
        return 'sorry_usage'  # not an error per se
    if 'universe' in msg_lower:
        return 'universe'
    if 'import' in msg_lower:
        return 'import'
    return 'other'


# ── Journal mining ───────────────────────────────────────────────────────

def mine_journals_for_blockers(journal_dir='JOURNAL'):
    """Extract structural blocker info from journals.

    Returns dict: decl_name -> {blockers: [...], false_statement: bool, mathlib_blocked: [...]}
    """
    blockers = defaultdict(lambda: {
        'blockers': [],
        'false_statement': False,
        'mathlib_blocked': [],
        'notes': [],
    })

    for path in sorted(glob.glob(os.path.join(journal_dir, 'session-*.md'))):
        try:
            with open(path, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        sid_m = re.search(r'session-(\d+)', path)
        sid = int(sid_m.group(1)) if sid_m else 0

        # Find backtick-enclosed names near blocker keywords
        # Use the FIRST backtick name on the line as the subject (most
        # journal entries lead with the sorry name being discussed)
        for line in content.split('\n'):
            names = re.findall(r'`([a-zA-Z_][\w.]*)`', line)
            if not names:
                continue
            # The subject is typically the first name on the line
            subject = names[0].lower()

            line_lower = line.lower()

            # False statement detection — only tag the subject
            if any(kw in line_lower for kw in ['false statement', 'statement was false',
                                                  'statement is false', 'provably false']):
                blockers[subject]['false_statement'] = True
                blockers[subject]['notes'].append(
                    f'session {sid}: false statement detected')

            # Mathlib blocker detection
            mathlib_match = re.search(
                r'(?:mathlib|upstream).*(?:missing|lacks|no |doesn.t have|gap|blocked)',
                line_lower)
            if mathlib_match or 'mathlib-blocked' in line_lower:
                blockers[subject]['mathlib_blocked'].append(
                    f'session {sid}: {line.strip()[:150]}')

            # Circular/vacuous detection — skip status-change lines
            # ("vacuous → open" is a status change, not an error)
            if any(kw in line_lower for kw in ['circular', 'tautolog']):
                blockers[subject]['notes'].append(
                    f'session {sid}: {line.strip()[:150]}')
            elif 'vacuous' in line_lower and '→' not in line and '->' not in line:
                blockers[subject]['notes'].append(
                    f'session {sid}: {line.strip()[:150]}')

            # Blocked-by detection
            blocked_match = re.search(
                r'`([^`]+)`.*(?:blocked by|depends on|needs|requires).*`([^`]+)`',
                line, re.IGNORECASE)
            if blocked_match:
                target = blocked_match.group(1).lower()
                blocker = blocked_match.group(2)
                blockers[target]['blockers'].append(blocker)

    return blockers


# ── Sorry matching ───────────────────────────────────────────────────────

def match_errors_to_sorrys(build_errors, sorrys):
    """Match build errors to nearby sorry declarations.

    Strategy: for each error at (file, line), find sorrys in the same file
    within ±30 lines. Closer sorrys are preferred.
    """
    PROXIMITY = 30

    # Index sorrys by file
    sorrys_by_file = defaultdict(list)
    for i, s in enumerate(sorrys):
        sorrys_by_file[s.get('file', '')].append((i, s))

    matches = defaultdict(list)  # sorry_index -> [error_info]

    for (filepath, err_line), errors in build_errors.items():
        file_sorrys = sorrys_by_file.get(filepath, [])
        if not file_sorrys:
            continue

        for error in errors:
            # Skip 'sorry_usage' — that's not an actionable error
            if error['type'] == 'sorry_usage':
                continue

            # Find closest sorry within proximity
            best_idx = None
            best_dist = PROXIMITY + 1
            for idx, s in file_sorrys:
                dist = abs(s.get('line', 0) - err_line)
                if dist < best_dist:
                    best_dist = dist
                    best_idx = idx

            if best_idx is not None:
                matches[best_idx].append(error)

    return matches


# ── Apply updates ────────────────────────────────────────────────────────

def apply_updates(db, build_errors, journal_blockers, dry_run=True):
    """Apply extracted metadata to sorry-db entries."""
    sorrys = db.get('sorrys', [])
    changes = []

    # Match build errors to sorrys
    error_matches = match_errors_to_sorrys(build_errors, sorrys)

    for idx, errors in error_matches.items():
        sorry = sorrys[idx]
        if sorry.get('status') == 'done':
            continue

        # Aggregate error info
        error_msgs = []
        typeclasses = []
        imports = []

        for err in errors:
            error_msgs.append(f'{err["type"]}: {err["message"][:200]}')
            if err.get('typeclass'):
                typeclasses.append(err['typeclass'])
            if err['type'] == 'unknown_id' and err.get('unknown_id', '').startswith('Mathlib'):
                imports.append(err['unknown_id'])

        # Build update
        update = {}
        combined_errors = '; '.join(error_msgs[:3])  # cap at 3 errors
        if combined_errors and combined_errors != sorry.get('known_elaborator_errors', ''):
            update['known_elaborator_errors'] = combined_errors

        if typeclasses and typeclasses != (sorry.get('missing_typeclasses') or []):
            update['missing_typeclasses'] = typeclasses[:5]

        if imports and imports != (sorry.get('required_mathlib_imports') or []):
            update['required_mathlib_imports'] = imports[:5]

        if update:
            changes.append({
                'name': sorry['name'],
                'file': sorry.get('file', ''),
                'line': sorry.get('line', '?'),
                'updates': update,
                'source': 'build_log',
            })

            if not dry_run:
                for key, val in update.items():
                    sorry[key] = val
                sorrys[idx] = sorry

    # Apply journal-mined blocker info
    if journal_blockers:
        name_to_idx = {}
        for i, s in enumerate(sorrys):
            decl = s.get('decl_name', '')
            if decl:
                name_to_idx[decl.lower()] = i
            name_parts = s.get('name', '').split()
            if len(name_parts) >= 2:
                name_to_idx[name_parts[-1].lower()] = i

        for decl_lower, info in journal_blockers.items():
            idx = name_to_idx.get(decl_lower)
            if idx is None:
                continue

            sorry = sorrys[idx]
            if sorry.get('status') == 'done':
                continue

            update = {}

            # Aggregate notes into known_elaborator_errors if not already set
            if info['notes'] and not sorry.get('known_elaborator_errors'):
                update['known_elaborator_errors'] = '; '.join(info['notes'][:3])

            if info['mathlib_blocked']:
                existing = sorry.get('required_mathlib_imports') or []
                new_imports = [mb for mb in info['mathlib_blocked']
                               if mb not in existing][:3]
                if new_imports:
                    update['required_mathlib_imports'] = (existing + new_imports)[:5]

            if update:
                changes.append({
                    'name': sorry['name'],
                    'file': sorry.get('file', ''),
                    'line': sorry.get('line', '?'),
                    'updates': update,
                    'source': 'journals',
                })

                if not dry_run:
                    for key, val in update.items():
                        sorry[key] = val
                    sorrys[idx] = sorry

    if not dry_run and changes:
        db['sorrys'] = sorrys
        save_db(db)

    return changes


# ── Main ─────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(
        description='Extract session errors into sorry-db metadata')
    parser.add_argument('--apply', action='store_true', help='Apply updates to .sorry-db')
    parser.add_argument('--from-journals', action='store_true',
                        help='Also mine journals for structural blockers')
    parser.add_argument('--build-log', default='.last-build-output',
                        help='Build log path (default: .last-build-output)')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='JSON output')
    args = parser.parse_args()

    if not os.path.exists('.sorry-db'):
        print("No .sorry-db found.", file=sys.stderr)
        sys.exit(1)

    build_errors = parse_build_errors(args.build_log)
    journal_blockers = mine_journals_for_blockers() if args.from_journals else {}

    if args.apply:
        # Serialize the whole load-modify-save span against concurrent
        # .sorry-db writers (attempt-log.py, sorry-scan.sh, the session
        # loop) under the shared .sorry-db.lock — same pattern as
        # attempt-log.py. Parsing above stays outside the lock so the
        # hold time is just the read-modify-write itself.
        with open('.sorry-db.lock', 'w') as lk:
            fcntl.flock(lk, fcntl.LOCK_EX)
            db = load_db()
            changes = apply_updates(db, build_errors, journal_blockers,
                                    dry_run=False)
    else:
        db = load_db()
        changes = apply_updates(db, build_errors, journal_blockers,
                                dry_run=True)

    if args.summary:
        build_count = sum(len(v) for v in build_errors.values())
        journal_count = len(journal_blockers)
        print(f"Error extraction: {build_count} build errors, "
              f"{journal_count} journal blockers, {len(changes)} sorry-db updates"
              f"{' (applied)' if args.apply else ' (dry-run)'}")
        return

    if args.json:
        json.dump(changes, sys.stdout, indent=2)
        return

    if not changes:
        print("  No metadata updates needed.")
        return

    action = "Applied" if args.apply else "Would update"
    print(f"  {action} {len(changes)} sorry-db entries:\n")

    for c in changes:
        print(f"    {c['name']}")
        print(f"      {c['file']}:{c['line']}  (source: {c['source']})")
        for key, val in c['updates'].items():
            if isinstance(val, list):
                val_str = ', '.join(str(v)[:80] for v in val[:3])
            else:
                val_str = str(val)[:150]
            print(f"      {key}: {val_str}")
        print()

    if not args.apply:
        print(f"  Run with --apply to update .sorry-db")


if __name__ == '__main__':
    main()

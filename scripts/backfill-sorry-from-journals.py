#!/usr/bin/env python3
"""
backfill-sorry-from-journals.py — Parse session journals and backfill
strategy/attempt data into .sorry-db.

Reads all JOURNAL/session-*.md files, extracts per-sorry data from
"## What we proved" and "## Sorry status changes" sections, and updates
matching entries in .sorry-db with attempt counts, notes, and strategy text.

Idempotent: uses session numbers to avoid double-counting. Running twice
produces the same result.

Usage:
  python3 scripts/backfill-sorry-from-journals.py             # apply changes
  python3 scripts/backfill-sorry-from-journals.py --dry-run   # preview only
  python3 scripts/backfill-sorry-from-journals.py --summary   # one-line summary
"""

import json
import os
import re
import sys
import argparse
import tempfile
from pathlib import Path
from datetime import datetime


# ---------------------------------------------------------------------------
# Journal parsing
# ---------------------------------------------------------------------------

def extract_session_number(filename: str) -> int | None:
    """Extract session number from filename like session-042.md."""
    m = re.search(r'session-(\d+)\.md$', filename)
    return int(m.group(1)) if m else None


def extract_session_date(text: str) -> str:
    """Extract date from journal header like '# Session 042 — 2026-03-17'."""
    m = re.search(r'#\s+Session\s+\d+\s*[—–-]\s*(\d{4}-\d{2}-\d{2})', text)
    return m.group(1) if m else ''


def extract_section(text: str, heading: str) -> str:
    """Extract content of a markdown section by heading (## level)."""
    # Match the heading, capture everything until the next ## heading or EOF
    pattern = re.compile(
        r'^##\s+' + re.escape(heading) + r'\b[^\n]*\n(.*?)(?=^##\s|\Z)',
        re.MULTILINE | re.DOTALL
    )
    m = pattern.search(text)
    return m.group(1).strip() if m else ''


def extract_sorry_status_entries(section: str) -> list[dict]:
    """Parse entries from the '## Sorry status changes' section.

    Handles formats like:
      - `theorem_name`: open → **done** (Agent 2)
      - `theorem_name`: open → **done**
      - `theorem_name` (File): open → **done** (Agent 1, strategy text)
      - `theorem_name`: open → done
      - `theorem_name`: open → stuck (Agent 4, recalibrated easy → hard)
      - `theorem_name`: NEW sorry (trivial, ...)
      - `IsClosed.isClosable`: open → done
    """
    entries = []
    for line in section.split('\n'):
        line = line.strip()
        if not line.startswith('-'):
            continue

        # Extract backtick-quoted name
        name_match = re.search(r'`([^`]+)`', line)
        if not name_match:
            # Try without backticks: "- theorem_name: open → done"
            name_match = re.match(r'-\s+(\S+)\s*[:(]', line)
            if not name_match:
                continue

        name = name_match.group(1).strip()

        # Skip metadata lines that aren't sorry names
        noise_names = {
            'Total', 'Open', 'Done', 'Tokens', 'Declarations', 'Net',
            'Scanner', 'Resolved', 'Reduced', 'open', 'done', 'stuck',
        }
        if name in noise_names:
            continue
        # Skip lines that are clearly scanner summaries
        if re.search(r'\d+\s+open.*\d+\s+done', line):
            continue

        # Determine outcome
        is_done = bool(re.search(r'\*\*done\*\*|→\s*done\b', line, re.IGNORECASE))
        is_stuck = bool(re.search(r'→\s*\*?stuck\*?\b', line, re.IGNORECASE))
        is_new = bool(re.search(r'\bNEW\s+sorry\b', line, re.IGNORECASE))

        if is_new:
            continue  # skip new sorrys, they aren't attempts on existing ones

        outcome = 'success' if is_done else ('fail' if is_stuck else 'unknown')

        # Extract strategy/context from parenthetical or after dash
        strategy = ''
        # Text after the arrow and "done"/"stuck"
        after_arrow = re.search(r'(?:\*\*done\*\*|→\s*(?:done|stuck))\s*[,(]\s*(.*?)\s*\)?$', line)
        if after_arrow:
            strategy = after_arrow.group(1).strip().rstrip(')')
            # Remove agent prefix like "Agent 2, "
            strategy = re.sub(r'^Agent\s+\d+[,;]?\s*', '', strategy).strip()

        entries.append({
            'name': name,
            'outcome': outcome,
            'strategy': strategy,
            'line': line,
        })

    return entries


def extract_proved_entries(section: str) -> list[dict]:
    """Parse entries from the '## What we proved' section.

    Handles formats like:
      - `theorem_name` — N lines, strategy description
      - `theorem_name` — PROVED. Strategy description.
      - `theorem_name` — STUCK. Blocker description.
      ### Agent N: File.lean
      - `theorem_name` — PROVED. Strategy description.
    """
    entries = []
    for line in section.split('\n'):
        line = line.strip()
        if not line.startswith('-'):
            continue

        # Extract backtick-quoted name
        name_match = re.search(r'`([^`]+)`', line)
        if not name_match:
            continue

        name = name_match.group(1).strip()

        # Skip names that look like file references or noise
        if name.endswith('.lean') or name.endswith('.sh') or name.endswith('.py'):
            continue
        if name in ('sorry', 'True', 'Prop', 'Type', 'import', 'native_decide'):
            continue

        # Determine outcome
        is_proved = bool(re.search(r'\bPROVED\b|\bproved\b|\bsorry-free\b|→\s*\*\*done\*\*', line))
        is_stuck = bool(re.search(r'\bSTUCK\b|\bstuck\b|\bblocked\b|\bNOT proved\b', line, re.IGNORECASE))

        if not is_proved and not is_stuck:
            # Could be a general mention — check for strategy info after dash
            pass

        outcome = 'success' if is_proved else ('fail' if is_stuck else 'unknown')

        # Extract strategy text after the name
        strategy = ''
        after_name = re.search(r'`[^`]+`\s*[—–-]\s*(.*?)$', line)
        if after_name:
            strategy = after_name.group(1).strip()
            # Clean up leading PROVED./STUCK.
            strategy = re.sub(r'^(?:PROVED|STUCK|NOT proved)[.\s]*', '', strategy, flags=re.IGNORECASE).strip()

        if strategy or outcome in ('success', 'fail'):
            entries.append({
                'name': name,
                'outcome': outcome,
                'strategy': strategy,
            })

    return entries


def parse_journal(filepath: str) -> dict:
    """Parse a single journal file and return extracted sorry data."""
    text = Path(filepath).read_text(encoding='utf-8')
    session_num = extract_session_number(filepath)
    session_date = extract_session_date(text)

    sorry_section = extract_section(text, 'Sorry status changes')
    proved_section = extract_section(text, 'What we proved')

    sorry_entries = extract_sorry_status_entries(sorry_section)
    proved_entries = extract_proved_entries(proved_section)

    # Merge: sorry_entries are authoritative for outcome, proved_entries add strategy
    # Build a combined dict keyed by name
    combined = {}

    for e in proved_entries:
        name = e['name']
        combined[name] = {
            'name': name,
            'outcome': e['outcome'],
            'strategy': e['strategy'],
            'session': session_num,
            'date': session_date,
        }

    # Sorry status entries override outcome (they're the canonical source)
    for e in sorry_entries:
        name = e['name']
        if name in combined:
            combined[name]['outcome'] = e['outcome']
            # Prefer proved_section strategy if it has more detail
            if e['strategy'] and not combined[name]['strategy']:
                combined[name]['strategy'] = e['strategy']
        else:
            combined[name] = {
                'name': name,
                'outcome': e['outcome'],
                'strategy': e['strategy'],
                'session': session_num,
                'date': session_date,
            }

    return {
        'session': session_num,
        'date': session_date,
        'entries': list(combined.values()),
    }


# ---------------------------------------------------------------------------
# Sorry-DB matching and updating
# ---------------------------------------------------------------------------

def load_db(path: str = '.sorry-db') -> dict:
    with open(path) as f:
        return json.load(f)


def save_db(db: dict, path: str = '.sorry-db'):
    with tempfile.NamedTemporaryFile('w', dir='.', suffix='.sorry-db.tmp', delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, path)


def build_sorry_index(db: dict) -> dict[str, int]:
    """Build name → index mapping for fast lookup.

    Indexes by both 'name' and 'decl_name' fields, plus cleaned variants
    (without kind prefix like 'theorem ', 'def ', 'instance ').
    """
    index = {}
    for i, sorry in enumerate(db.get('sorrys', [])):
        name = sorry.get('name', '')
        decl_name = sorry.get('decl_name', '')

        # Index by exact name and decl_name
        if name:
            index[name] = i
        if decl_name and decl_name != name:
            index[decl_name] = i

        # Also index by name without kind prefix
        # e.g., "theorem liealgebra_simple" → "liealgebra_simple"
        for field in (name, decl_name):
            if not field:
                continue
            cleaned = re.sub(r'^(?:theorem|def|instance|lemma|noncomputable def|noncomputable instance)\s+', '', field)
            if cleaned and cleaned != field:
                index[cleaned] = i

    return index


def find_sorry_idx(index: dict[str, int], name: str) -> int | None:
    """Find a sorry entry by name, trying exact match then cleaned variants."""
    # Exact match
    if name in index:
        return index[name]

    # Strip common prefixes that journals sometimes include
    cleaned = re.sub(r'^(?:theorem|def|instance|lemma)\s+', '', name)
    if cleaned in index:
        return index[cleaned]

    # Try with dots replaced (sometimes journals use _ where DB uses .)
    dotted = name.replace('_', '.')
    if dotted in index:
        return index[dotted]

    # Try last component only (e.g., "expMap" matching "SpecialUnitaryGroup.expMap")
    for key, idx in index.items():
        if key.endswith('.' + name) or key.endswith(' ' + name):
            return idx

    return None


def sessions_already_recorded(sorry: dict) -> set[int]:
    """Extract session numbers already recorded in attempt_history or last_attempt_notes."""
    recorded = set()

    # Check attempt_history
    for attempt in sorry.get('attempt_history', []):
        s = attempt.get('session')
        if s is not None:
            recorded.add(int(s))

    # Check last_attempt_notes for session references like "[session 42]" or "session 42"
    notes = sorry.get('last_attempt_notes', '')
    for m in re.finditer(r'\[session[- ](\d+)\]|session[- ](\d+)', notes, re.IGNORECASE):
        num = m.group(1) or m.group(2)
        if num:
            recorded.add(int(num))

    return recorded


def backfill(db: dict, journals: list[dict], dry_run: bool = False) -> dict:
    """Backfill sorry-db from parsed journal data. Returns stats."""
    index = build_sorry_index(db)
    sorrys = db.get('sorrys', [])

    stats = {
        'sorrys_updated': 0,
        'journals_used': 0,
        'new_attempts': 0,
        'strategy_fills': 0,
        'not_found': [],
        'already_recorded': 0,
        'changes': [],  # for dry-run display
    }

    journals_with_entries = set()

    for journal in sorted(journals, key=lambda j: j['session'] or 0):
        session_num = journal['session']
        session_date = journal['date']

        for entry in journal['entries']:
            name = entry['name']
            idx = find_sorry_idx(index, name)

            if idx is None:
                stats['not_found'].append((name, session_num))
                continue

            sorry = sorrys[idx]
            recorded_sessions = sessions_already_recorded(sorry)

            # --- Idempotency check ---
            if session_num is not None and session_num in recorded_sessions:
                stats['already_recorded'] += 1
                continue

            journals_with_entries.add(session_num)
            updated = False

            # --- Add attempt to attempt_history ---
            if entry['outcome'] in ('success', 'fail'):
                attempt = {
                    'session': session_num,
                    'strategy': entry['strategy'] or '(from journal)',
                    'result': entry['outcome'],
                    'reason': entry['strategy'] if entry['outcome'] == 'fail' else '',
                    'timestamp': f"{session_date}T00:00:00" if session_date else datetime.now().isoformat(),
                    'source': 'backfill',
                }

                if 'attempt_history' not in sorry:
                    sorry['attempt_history'] = []
                sorry['attempt_history'].append(attempt)

                # Update legacy fields
                sorry['attempts'] = len(sorry['attempt_history'])
                sorry['last_attempt'] = attempt['timestamp']
                notes_prefix = f"[session {session_num}] " if session_num else ''
                sorry['last_attempt_notes'] = f"{notes_prefix}[{entry['outcome']}] {entry['strategy'] or '(from journal)'}"

                stats['new_attempts'] += 1
                updated = True

                stats['changes'].append(
                    f"  {sorry.get('decl_name', name)}: +attempt session {session_num} "
                    f"({entry['outcome']}{', ' + entry['strategy'][:60] if entry['strategy'] else ''})"
                )

            # --- Backfill strategy if empty ---
            if entry['strategy'] and not sorry.get('strategy'):
                if not dry_run:
                    sorry['strategy'] = entry['strategy']
                stats['strategy_fills'] += 1
                updated = True
                stats['changes'].append(
                    f"  {sorry.get('decl_name', name)}: strategy ← \"{entry['strategy'][:80]}\""
                )

            # --- Confirm done status ---
            if entry['outcome'] == 'success' and sorry.get('status') != 'done':
                stats['changes'].append(
                    f"  {sorry.get('decl_name', name)}: status is '{sorry.get('status')}' "
                    f"but journal says done (session {session_num}) — NOT overriding "
                    f"(sorry scanner is authoritative)"
                )

            if updated:
                stats['sorrys_updated'] += 1
                if not dry_run:
                    sorrys[idx] = sorry

    stats['journals_used'] = len(journals_with_entries)
    return stats


# ---------------------------------------------------------------------------
# Legacy migration: attempts > 0 but empty attempt_history
# ---------------------------------------------------------------------------

def migrate_legacy_attempts(db: dict, dry_run: bool = False) -> dict:
    """Migrate orphan entries that have attempts > 0 but empty attempt_history.

    Parses last_attempt_notes to synthesize attempt_history entries.
    Handles formats:
      [session N] [success/fail] (reason)
      [fail] reason
      proved: description (session N)
      Session N analysis: description
      Plain text descriptions
    """
    sorrys = db.get('sorrys', [])
    stats = {'migrated': 0, 'changes': []}

    for sorry in sorrys:
        attempts = sorry.get('attempts', 0)
        history = sorry.get('attempt_history', [])
        if attempts == 0 or history:
            continue  # skip: no legacy data or already has history

        notes = sorry.get('last_attempt_notes', '')
        last_ts = sorry.get('last_attempt', '')
        if not notes:
            continue

        # Parse session number from notes
        session = None
        m = re.search(r'\[session[- ](\d+)\]|[Ss]ession\s+(\d+)', notes)
        if m:
            session = int(m.group(1) or m.group(2))

        # Parse outcome
        outcome = 'unknown'
        if re.search(r'\[success\]|\bproved\b|\bsuccess\b|\bsorry-free\b', notes, re.IGNORECASE):
            outcome = 'success'
        elif re.search(r'\[fail\]|\bfail\b|\bstuck\b|\bblocked\b|\bFALSE\b|\bDeprecated\b', notes, re.IGNORECASE):
            outcome = 'fail'

        # Parse strategy: strip [session N], [success/fail], leading noise
        strategy = notes
        strategy = re.sub(r'\[session[- ]\d+\]\s*', '', strategy)
        strategy = re.sub(r'\[(?:success|fail)\]\s*', '', strategy)
        strategy = re.sub(r'^\(from journal\)\s*', '', strategy)
        strategy = strategy.strip()
        if not strategy:
            strategy = '(migrated from legacy notes)'

        attempt = {
            'session': session,
            'strategy': strategy,
            'result': outcome,
            'reason': strategy if outcome == 'fail' else '',
            'timestamp': last_ts or datetime.now().isoformat(),
            'source': 'legacy_migration',
        }

        if not dry_run:
            sorry['attempt_history'] = [attempt]

        name = sorry.get('decl_name', sorry.get('name', '?'))
        stats['migrated'] += 1
        stats['changes'].append(
            f"  {name}: migrated legacy attempt "
            f"(session {session}, {outcome}, \"{strategy[:60]}\")"
        )

    return stats


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description='Backfill .sorry-db strategy/attempt data from session journals'
    )
    parser.add_argument('--dry-run', action='store_true',
                        help='Show what would change without writing')
    parser.add_argument('--summary', action='store_true',
                        help='Print a one-line summary only')
    parser.add_argument('--verbose', '-v', action='store_true',
                        help='Show unmatched entries')
    parser.add_argument('--journal-dir', default='JOURNAL',
                        help='Directory containing session journals (default: JOURNAL)')
    parser.add_argument('--sorry-db', default='.sorry-db',
                        help='Path to sorry-db file (default: .sorry-db)')
    args = parser.parse_args()

    # Find all journal files
    journal_dir = Path(args.journal_dir)
    if not journal_dir.is_dir():
        print(f"Error: journal directory '{journal_dir}' not found", file=sys.stderr)
        sys.exit(1)

    journal_files = sorted(journal_dir.glob('session-*.md'))
    if not journal_files:
        print(f"No session journal files found in {journal_dir}", file=sys.stderr)
        sys.exit(1)

    # Parse all journals
    journals = []
    for jf in journal_files:
        try:
            parsed = parse_journal(str(jf))
            if parsed['entries']:
                journals.append(parsed)
        except Exception as e:
            print(f"Warning: failed to parse {jf.name}: {e}", file=sys.stderr)

    # Load sorry-db
    if not os.path.exists(args.sorry_db):
        print(f"Error: {args.sorry_db} not found", file=sys.stderr)
        sys.exit(1)

    db = load_db(args.sorry_db)

    # Run backfill
    stats = backfill(db, journals, dry_run=args.dry_run)

    # Migrate legacy orphans (attempts > 0, no attempt_history)
    legacy_stats = migrate_legacy_attempts(db, dry_run=args.dry_run)
    stats['legacy_migrated'] = legacy_stats['migrated']
    stats['changes'].extend(legacy_stats['changes'])

    # Summary mode
    if args.summary:
        legacy_note = f", {legacy_stats['migrated']} legacy migrated" if legacy_stats['migrated'] else ''
        print(
            f"Backfilled {stats['sorrys_updated']} sorrys from "
            f"{stats['journals_used']} journals "
            f"({stats['new_attempts']} new attempts, "
            f"{stats['strategy_fills']} strategy fills{legacy_note})"
        )
        return

    # Detailed output
    if args.dry_run:
        print("=== DRY RUN (no changes written) ===\n")

    if stats['changes']:
        print("Changes:")
        for change in stats['changes']:
            print(change)
        print()

    if args.verbose and stats['not_found']:
        print(f"Unmatched entries ({len(stats['not_found'])}):")
        for name, session in stats['not_found']:
            print(f"  `{name}` (session {session})")
        print()

    if stats['already_recorded']:
        print(f"Skipped {stats['already_recorded']} already-recorded attempts (idempotent)")

    print(
        f"\nBackfilled {stats['sorrys_updated']} sorrys from "
        f"{stats['journals_used']} journals "
        f"({stats['new_attempts']} new attempts, "
        f"{stats['strategy_fills']} strategy fills)"
    )

    total_journals = len(journal_files)
    journals_with_data = len([j for j in journals if j['entries']])
    print(f"Scanned {total_journals} journals, {journals_with_data} had extractable sorry data")

    # Write unless dry-run
    has_changes = stats['new_attempts'] > 0 or stats['strategy_fills'] > 0 or stats.get('legacy_migrated', 0) > 0
    if not args.dry_run and has_changes:
        save_db(db, args.sorry_db)
        print(f"Wrote updated {args.sorry_db}")
    elif not args.dry_run:
        print("No changes needed")


if __name__ == '__main__':
    main()

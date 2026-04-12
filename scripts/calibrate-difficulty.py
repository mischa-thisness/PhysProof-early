#!/usr/bin/env python3
"""
calibrate-difficulty.py — Auto-update sorry-db difficulty from journal calibrations

Parses "Difficulty calibration" sections from all session journals, extracts
expected-vs-actual assessments, and updates .sorry-db difficulty fields.

Usage:
  python3 scripts/calibrate-difficulty.py              # dry-run: show what would change
  python3 scripts/calibrate-difficulty.py --apply       # apply updates to .sorry-db
  python3 scripts/calibrate-difficulty.py --summary     # one-line for session briefing
"""

import json
import os
import re
import sys
import glob
import argparse
from datetime import datetime


DIFFICULTIES = ['trivial', 'easy', 'medium', 'hard', 'very-hard']
DIFFICULTY_ALIASES = {
    'very hard': 'very-hard',
    'very-hard': 'very-hard',
    'trivial': 'trivial',
    'easy': 'easy',
    'medium': 'medium',
    'moderate': 'medium',
    'hard': 'hard',
    'difficult': 'hard',
}


def parse_calibrations(journal_dir='JOURNAL'):
    """Extract difficulty calibrations from all session journals."""
    calibrations = []
    journals = sorted(glob.glob(os.path.join(journal_dir, 'session-*.md')))

    for jpath in journals:
        session_match = re.search(r'session-(\d+)', jpath)
        session_num = int(session_match.group(1)) if session_match else 0

        with open(jpath, 'r', errors='replace') as f:
            content = f.read()

        # Find "Difficulty calibration" section
        cal_match = re.search(
            r'##\s*Difficulty\s+calibration\s*\n(.*?)(?=\n##\s|\Z)',
            content, re.DOTALL | re.IGNORECASE
        )
        if not cal_match:
            continue

        section = cal_match.group(1)

        # Parse entries like:
        #   - `foo`: expected trivial, actual hard (reason)
        #   - `bar` — trivial → medium (needs basis construction)
        #   - `baz`: MEDIUM (was listed as easy)
        for line in section.split('\n'):
            line = line.strip()
            if not line or line.startswith('#'):
                continue

            # Extract declaration name (in backticks or bold)
            name_match = re.search(r'[`*]([a-zA-Z_][\w.]*)[`*]', line)
            if not name_match:
                continue
            decl_name = name_match.group(1)

            # Extract actual difficulty
            actual = None
            line_lower = line.lower()

            # Pattern: "actual DIFF" or "→ DIFF" or "was DIFF1, is DIFF2"
            for pattern in [
                r'actual\s+(\w[\w-]*)',
                r'[→→]\s*(\w[\w-]*)',
                r'is\s+(\w[\w-]*)',
                r'revised?\s+(?:to\s+)?(\w[\w-]*)',
            ]:
                m = re.search(pattern, line_lower)
                if m:
                    candidate = DIFFICULTY_ALIASES.get(m.group(1), m.group(1))
                    if candidate in DIFFICULTIES:
                        actual = candidate
                        break

            # Fallback: any difficulty word in ALL CAPS
            if not actual:
                for word in DIFFICULTIES:
                    if word.upper() in line:
                        actual = word
                        break

            if actual:
                calibrations.append({
                    'decl_name': decl_name,
                    'actual_difficulty': actual,
                    'session': session_num,
                    'source_line': line.strip(),
                })

    return calibrations


def apply_calibrations(calibrations, db, dry_run=True):
    """Apply calibrations to sorry-db, preferring the most recent session."""
    sorrys = db.get('sorrys', [])

    # Build name → sorry index map (by decl_name or name substring)
    name_map = {}
    for i, s in enumerate(sorrys):
        # Try decl_name first
        dn = s.get('decl_name', '')
        if dn:
            name_map[dn] = i
            # Also map the short name (after last dot)
            short = dn.rsplit('.', 1)[-1] if '.' in dn else dn
            name_map.setdefault(short, i)
        # Also map display name parts
        name_parts = s.get('name', '').split()
        if len(name_parts) >= 2:
            name_map.setdefault(name_parts[-1], i)

    # Group calibrations by decl_name, keep most recent
    latest = {}
    for cal in calibrations:
        dn = cal['decl_name']
        if dn not in latest or cal['session'] > latest[dn]['session']:
            latest[dn] = cal

    changes = []
    for dn, cal in sorted(latest.items()):
        idx = name_map.get(dn)
        if idx is None:
            continue

        sorry = sorrys[idx]
        if sorry.get('status') == 'done':
            continue

        old_diff = sorry.get('difficulty', '?')
        new_diff = cal['actual_difficulty']

        if old_diff == new_diff:
            continue

        # Don't overwrite a difficulty that was set MORE recently than the journal entry
        # (e.g., via update-sorry.py --difficulty or attempt-log.py)
        cal_source = sorry.get('calibration_source', '')
        if cal_source:
            try:
                prev_session = int(cal_source.split()[-1])
                if prev_session >= cal['session']:
                    continue  # sorry-db was updated by a newer session
            except (ValueError, IndexError):
                pass
        attempt_history = sorry.get('attempt_history', [])
        if attempt_history:
            last_attempt_session = max(a.get('session', 0) for a in attempt_history)
            if last_attempt_session > cal['session']:
                continue  # a more recent attempt overrides older journal calibration

        changes.append({
            'name': sorry['name'],
            'old': old_diff,
            'new': new_diff,
            'session': cal['session'],
            'source': cal['source_line'],
        })

        if not dry_run:
            sorry['difficulty'] = new_diff
            if 'calibration_source' not in sorry:
                sorry['calibration_source'] = f"session {cal['session']}"
            sorrys[idx] = sorry

    if not dry_run and changes:
        db['sorrys'] = sorrys
        import tempfile
        with tempfile.NamedTemporaryFile('w', dir='.', suffix='.sorry-db.tmp', delete=False) as tmp:
            json.dump(db, tmp, indent=2)
            tmp_path = tmp.name
        os.replace(tmp_path, '.sorry-db')

    return changes


def auto_calibrate(db, dry_run=True):
    """Auto-calibrate difficulty from observable signals (no journal input needed).

    Rules:
      1. trivial/easy + 2+ failed attempts -> escalate one level
      2. 3+ sessions with attempts, no success -> escalate regardless
      3. hard/very-hard + proved with 0 failed attempts -> de-escalate
    """
    sorrys = db.get('sorrys', [])
    changes = []

    for i, sorry in enumerate(sorrys):
        if sorry.get('status') == 'done':
            continue

        difficulty = sorry.get('difficulty', 'unknown')
        if difficulty == 'unknown':
            continue

        history = sorry.get('attempt_history', [])
        if not history:
            continue

        failed = [a for a in history if a.get('result') == 'fail']
        sessions_attempted = len(set(a.get('session', 0) for a in history))
        any_success = any(a.get('result') == 'success' for a in history)

        new_diff = None
        reason = None

        # Rule 1: easy sorrys with repeated failures
        if difficulty in ('trivial', 'easy') and len(failed) >= 2:
            new_diff = 'easy' if difficulty == 'trivial' else 'medium'
            reason = f"{len(failed)} failed attempts"

        # Rule 2: cross-session failures
        if not new_diff and sessions_attempted >= 3 and not any_success:
            diff_idx = DIFFICULTIES.index(difficulty) if difficulty in DIFFICULTIES else -1
            if diff_idx >= 0 and diff_idx < len(DIFFICULTIES) - 1:
                new_diff = DIFFICULTIES[min(diff_idx + 1, len(DIFFICULTIES) - 1)]
                reason = f"attempted in {sessions_attempted} sessions without success"

        if new_diff and new_diff != difficulty:
            changes.append({
                'name': sorry.get('name', ''),
                'old': difficulty,
                'new': new_diff,
                'session': 0,
                'source': f'auto-calibrate: {reason}',
            })

            if not dry_run:
                sorry['difficulty'] = new_diff
                sorry['calibration_source'] = f'auto-calibrate ({reason})'
                sorrys[i] = sorry

    # Rule 3: de-escalate proved sorrys (update done entries for future reference)
    for i, sorry in enumerate(sorrys):
        if sorry.get('status') != 'done':
            continue
        difficulty = sorry.get('difficulty', 'unknown')
        history = sorry.get('attempt_history', [])
        if not history:
            continue

        failed = [a for a in history if a.get('result') == 'fail']

        if difficulty in ('hard', 'very-hard') and len(failed) == 0:
            new_diff = 'medium' if difficulty == 'hard' else 'hard'
            cal_source = sorry.get('calibration_source', '')
            if 'auto-calibrate' in cal_source:
                continue  # already auto-calibrated

            changes.append({
                'name': sorry.get('name', ''),
                'old': difficulty,
                'new': new_diff,
                'session': 0,
                'source': f'auto-calibrate: proved with 0 failures (was {difficulty})',
            })
            if not dry_run:
                sorry['difficulty'] = new_diff
                sorry['calibration_source'] = 'auto-calibrate (de-escalation)'
                sorrys[i] = sorry

    if not dry_run and changes:
        db['sorrys'] = sorrys
        import tempfile
        with tempfile.NamedTemporaryFile('w', dir='.', suffix='.sorry-db.tmp', delete=False) as tmp:
            json.dump(db, tmp, indent=2)
            tmp_path = tmp.name
        os.replace(tmp_path, '.sorry-db')

    return changes


def main():
    parser = argparse.ArgumentParser(description='Auto-calibrate sorry difficulty from journals')
    parser.add_argument('--apply', action='store_true', help='Apply changes to .sorry-db')
    parser.add_argument('--auto', action='store_true',
                        help='Auto-calibrate from observable signals (no journal input)')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    args = parser.parse_args()

    if args.auto:
        db = json.load(open('.sorry-db'))
        changes = auto_calibrate(db, dry_run=not args.apply)
        if not changes:
            print("  Auto-calibration: 0 changes needed.")
        else:
            action = "Applied" if args.apply else "Would change"
            print(f"  Auto-calibration: {action} {len(changes)} difficulty ratings:")
            for c in changes:
                print(f"    {c['name']:45s}  {c['old']:10s} -> {c['new']:10s}  ({c['source']})")
            if not args.apply:
                print(f"\n  Run with --auto --apply to update .sorry-db")
        return

    calibrations = parse_calibrations()

    if args.summary:
        if not calibrations:
            print("Difficulty calibration: 0 entries found in journals")
        else:
            sessions_with = len(set(c['session'] for c in calibrations))
            print(f"Difficulty calibration: {len(calibrations)} entries from {sessions_with} sessions")
        return

    if not calibrations:
        print("  No difficulty calibrations found in journals.")
        return

    db = json.load(open('.sorry-db'))
    changes = apply_calibrations(calibrations, db, dry_run=not args.apply)

    if not changes:
        print(f"  {len(calibrations)} calibrations parsed, 0 changes needed (all match or already done).")
        return

    action = "Applied" if args.apply else "Would change"
    print(f"  {action} {len(changes)} difficulty ratings:")
    for c in changes:
        print(f"    {c['name']:45s}  {c['old']:10s} -> {c['new']:10s}  (session {c['session']})")

    if not args.apply:
        print(f"\n  Run with --apply to update .sorry-db")


if __name__ == '__main__':
    main()

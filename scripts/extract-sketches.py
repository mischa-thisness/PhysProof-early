#!/usr/bin/env python3
"""
extract-sketches.py — Extract and track proof sketch progress from Lean files.

Proof sketches are partial proof attempts preserved in comments with the format:
  -- SKETCH: <sorry_name>
  -- have h1 : Type1 := ...  (proved)
  -- have h2 : Type2 := ...  (proved)
  -- have h3 : Type3 := sorry  (gap)
  -- exact h3.trans h1  (needs h3)
  -- END SKETCH

This script:
  1. Parses SKETCH blocks from all Lean files
  2. Counts proved vs gap steps to compute progress (0.0-1.0)
  3. Cross-references with .sorry-db to enrich metadata
  4. Outputs .sketch-db.json for the dashboard and session briefing
  5. Reports which sketches are closest to completion

Usage:
  python3 scripts/extract-sketches.py               # full report
  python3 scripts/extract-sketches.py --summary      # one-line per sketch
  python3 scripts/extract-sketches.py --json          # machine-readable
  python3 scripts/extract-sketches.py --near-complete # sketches > 70% done
"""

import json
import os
import re
import sys
import argparse
import glob
from datetime import datetime

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".sketch-db.json")

# Match SKETCH blocks in Lean comments
SKETCH_START_RE = re.compile(r'--\s*SKETCH:\s*(\S+)')
SKETCH_END_RE = re.compile(r'--\s*END\s+SKETCH')
# Match individual sketch steps
SKETCH_STEP_RE = re.compile(r'--\s*(have|let|show|suffices|calc|exact|apply|rw|simp)\s+')
# Gap indicators
GAP_RE = re.compile(r'sorry|TODO|MISSING|GAP|needs|blocked', re.IGNORECASE)


def extract_sketches_from_file(filepath):
    """Parse all SKETCH blocks from a single Lean file."""
    rel_path = os.path.relpath(filepath, PROJECT_DIR)
    sketches = []

    try:
        with open(filepath, encoding='utf-8', errors='replace') as f:
            lines = f.readlines()
    except OSError:
        return []

    i = 0
    while i < len(lines):
        line = lines[i]
        m = SKETCH_START_RE.search(line)
        if m:
            target_name = m.group(1)
            start_line = i + 1
            steps = []
            proved_steps = 0
            gap_steps = 0
            gap_reasons = []

            i += 1
            while i < len(lines):
                sline = lines[i]
                if SKETCH_END_RE.search(sline):
                    break
                if SKETCH_STEP_RE.search(sline):
                    step_text = sline.strip().lstrip('- ').lstrip()
                    if GAP_RE.search(sline):
                        gap_steps += 1
                        gap_reasons.append(step_text[:80])
                    else:
                        proved_steps += 1
                    steps.append({
                        "line": i + 1,
                        "text": step_text[:120],
                        "status": "gap" if GAP_RE.search(sline) else "proved"
                    })
                i += 1

            total = proved_steps + gap_steps
            progress = proved_steps / total if total > 0 else 0.0

            sketches.append({
                "target": target_name,
                "file": rel_path,
                "start_line": start_line,
                "end_line": i + 1,
                "steps": steps,
                "proved_steps": proved_steps,
                "gap_steps": gap_steps,
                "total_steps": total,
                "progress": round(progress, 2),
                "gap_reasons": gap_reasons,
            })
        i += 1

    return sketches


def extract_implicit_sketches(filepath):
    """Extract implicit sketch progress from sorry'd proofs that have partial work.

    Looks for patterns like:
      theorem foo : ... := by
        have h1 : ... := ...     -- (proved step)
        have h2 : ... := ...     -- (proved step)
        sorry                    -- (gap)
    """
    rel_path = os.path.relpath(filepath, PROJECT_DIR)
    sketches = []

    try:
        with open(filepath, encoding='utf-8', errors='replace') as f:
            content = f.read()
            lines = content.split('\n')
    except OSError:
        return []

    # Find theorem/lemma declarations that end with sorry
    decl_re = re.compile(
        r'^\s*(?:private\s+|protected\s+)?(?:theorem|lemma)\s+(\S+)',
        re.MULTILINE
    )

    for m in decl_re.finditer(content):
        name = m.group(1)
        start_pos = m.start()
        start_line = content[:start_pos].count('\n')

        # Find the proof body (after := by or :=)
        body_start = content.find(':= by', start_pos)
        if body_start == -1:
            body_start = content.find(':=', start_pos)
        if body_start == -1:
            continue

        # Extract proof body until next top-level declaration
        body_end = len(content)
        next_decl = re.search(
            r'\n(?:private\s+|protected\s+)?(?:theorem|lemma|def|noncomputable|instance|structure|class)\s',
            content[body_start + 5:]
        )
        if next_decl:
            body_end = body_start + 5 + next_decl.start()

        proof_body = content[body_start:body_end]
        body_lines = proof_body.split('\n')

        # Count substantive proof steps vs sorrys
        proved_steps = 0
        gap_steps = 0
        for bl in body_lines:
            stripped = bl.strip()
            if stripped.startswith('--') or not stripped:
                continue
            if re.match(r'(have|let|show|suffices|calc|obtain|cases|induction|intro|rcases|ext)\b', stripped):
                if 'sorry' in stripped:
                    gap_steps += 1
                else:
                    proved_steps += 1
            elif stripped == 'sorry':
                gap_steps += 1

        total = proved_steps + gap_steps
        if total >= 3 and gap_steps > 0:  # Only track non-trivial partial proofs
            progress = proved_steps / total if total > 0 else 0.0
            sketches.append({
                "target": name,
                "file": rel_path,
                "start_line": start_line + 1,
                "end_line": start_line + len(body_lines),
                "proved_steps": proved_steps,
                "gap_steps": gap_steps,
                "total_steps": total,
                "progress": round(progress, 2),
                "implicit": True,
                "gap_reasons": [],
            })

    return sketches


def main():
    parser = argparse.ArgumentParser(description="Extract proof sketch progress")
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--near-complete', action='store_true',
                        help="Show only sketches over 70 percent complete")
    parser.add_argument('--target', type=str, help="Filter by target name")
    args = parser.parse_args()

    all_sketches = []
    lean_files = sorted(glob.glob(os.path.join(LEAN_DIR, '**/*.lean'), recursive=True))

    for filepath in lean_files:
        # Explicit SKETCH blocks
        all_sketches.extend(extract_sketches_from_file(filepath))
        # Implicit partial proofs
        all_sketches.extend(extract_implicit_sketches(filepath))

    if args.target:
        all_sketches = [s for s in all_sketches
                        if args.target.lower() in s['target'].lower()]

    if args.near_complete:
        all_sketches = [s for s in all_sketches if s['progress'] >= 0.7]

    # Sort by progress descending (closest to completion first)
    all_sketches.sort(key=lambda s: (-s['progress'], -s['total_steps']))

    # Cross-reference with sorry-db
    sorry_db = {}
    if os.path.exists(SORRY_DB):
        with open(SORRY_DB) as f:
            db = json.load(f)
        for s in db.get('sorrys', []):
            sorry_db[s.get('decl_name', '')] = s

    for sketch in all_sketches:
        sorry_entry = sorry_db.get(sketch['target'], {})
        sketch['difficulty'] = sorry_entry.get('difficulty', 'unknown')
        sketch['blocks_count'] = len(sorry_entry.get('blocks', []))
        sketch['sorry_status'] = sorry_entry.get('status', 'unknown')

    # Build report
    report = {
        "generated": datetime.now().isoformat(),
        "total_sketches": len(all_sketches),
        "explicit_sketches": sum(1 for s in all_sketches if not s.get('implicit')),
        "implicit_sketches": sum(1 for s in all_sketches if s.get('implicit')),
        "avg_progress": round(sum(s['progress'] for s in all_sketches) / max(len(all_sketches), 1), 2),
        "near_complete": sum(1 for s in all_sketches if s['progress'] >= 0.7),
        "sketches": all_sketches,
    }

    with open(OUTPUT_PATH, 'w') as f:
        json.dump(report, f, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
        return

    print(f"\n{'='*60}")
    print(f"  PROOF SKETCH PROGRESS REPORT")
    print(f"  {report['total_sketches']} sketches found "
          f"({report['explicit_sketches']} explicit, {report['implicit_sketches']} implicit)")
    print(f"  Average progress: {report['avg_progress']*100:.0f}%")
    print(f"  Near-complete (>70%): {report['near_complete']}")
    print(f"{'='*60}\n")

    for s in all_sketches:
        tag = "SKETCH" if not s.get('implicit') else "PARTIAL"
        bar_len = 20
        filled = int(s['progress'] * bar_len)
        bar = '#' * filled + '.' * (bar_len - filled)

        if args.summary:
            print(f"  [{tag:7s}] {s['target']:45s} [{bar}] {s['progress']*100:5.1f}% "
                  f"({s['proved_steps']}/{s['total_steps']} steps)")
        else:
            print(f"  {s['target']}")
            print(f"    File: {s['file']}:{s['start_line']}")
            print(f"    Progress: [{bar}] {s['progress']*100:.1f}% "
                  f"({s['proved_steps']} proved, {s['gap_steps']} gaps)")
            print(f"    Type: {tag}  Difficulty: {s.get('difficulty', '?')}  "
                  f"Blocks: {s.get('blocks_count', 0)}")
            if s.get('gap_reasons'):
                for reason in s['gap_reasons'][:3]:
                    print(f"    Gap: {reason}")
            print()

    print(f"  Report saved to {OUTPUT_PATH}")


if __name__ == '__main__':
    main()

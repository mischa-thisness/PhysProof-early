#!/usr/bin/env python3
"""
sorry-doc-audit.py — Audit sorry documentation completeness and noncomputable creep.

Two checks in one:

1. SORRY DOCUMENTATION: Every sorry should have a SORRY STATUS block with:
   - SORRY STATUS: (required)
   - DIFFICULTY: (required)
   - STRATEGY: (recommended)
   - REFERENCE: (recommended)
   Sorrys without documentation slow down future sessions.

2. NONCOMPUTABLE CREEP: ItFromBit files MUST be computable (the whole point).
   Analysis/QFT files are expected to be noncomputable. This checks boundaries.

Usage:
  python3 scripts/sorry-doc-audit.py               # full report
  python3 scripts/sorry-doc-audit.py --summary      # one-line summary
  python3 scripts/sorry-doc-audit.py --json          # machine-readable
"""

import json
import os
import re
import sys
import argparse
import glob
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")

# ItFromBit files MUST be computable
COMPUTABLE_REQUIRED = [
    'Foundations/ItFromBit/',
]

# These files are expected to be noncomputable
NONCOMPUTABLE_EXPECTED = [
    'Analysis/',
    'Physics/',
    'Geometry/',
    'Targets/',
]


# ============================================================
# Sorry documentation audit
# ============================================================

REQUIRED_FIELDS = ['SORRY STATUS']
RECOMMENDED_FIELDS = ['DIFFICULTY', 'STRATEGY', 'REFERENCE']

def audit_sorry_docs(lean_dir):
    """Check sorry documentation completeness.

    Sorrys carrying a `HONEST_OPEN_GAP` marker comment within ±20 lines are
    counted as `permanent_admission` and exempted from the SORRY STATUS field
    requirement: paper-§8 admissions document themselves via full-paragraph
    docstrings + an inline DO-NOT-DISCHARGE marker, not via the structured
    block. See heartbeat 90 + session 308 single-source-of-truth note.
    """
    findings = []
    stats = {
        'total_sorrys': 0,
        'documented': 0,
        'fully_documented': 0,
        'undocumented': 0,
        'partial': 0,
        'permanent_admission': 0,
    }

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
                lines = content.split('\n')
        except OSError:
            continue

        # Find all sorry occurrences (outside comments — simplified check)
        # Strip block comments first
        clean = re.sub(r'/-.*?-/', '', content, flags=re.DOTALL)
        clean_lines = clean.split('\n')

        # Build mapping from clean-line index to original-file line number.
        # After stripping block comments, we need to find each clean line
        # in the original to report correct line numbers.
        # Strategy: find the sorry in the original file by matching
        # the surrounding code context.

        for i, line in enumerate(clean_lines):
            # Skip line comments
            code_part = line.split('--')[0] if '--' in line else line
            if 'sorry' not in code_part:
                continue

            # Check for sorry keyword (not inside a string or name)
            if not re.search(r'\bsorry\b', code_part):
                continue

            stats['total_sorrys'] += 1

            # Find the original line number by searching for this sorry
            # in the original file. Use the stripped line's content to match.
            stripped_sorry_line = line.rstrip()
            line_num = i + 1  # fallback: stripped line number
            for orig_idx, orig_line in enumerate(lines):
                orig_code = orig_line.split('--')[0] if '--' in orig_line else orig_line
                if re.search(r'\bsorry\b', orig_code) and orig_line.rstrip() == stripped_sorry_line:
                    line_num = orig_idx + 1
                    break

            # Look for SORRY STATUS comment within 15 lines after sorry
            # Use clean_lines (not original lines) to match the sorry's
            # position in the stripped content
            context_start = max(0, i - 2)
            context_end = min(len(clean_lines), i + 16)
            context = '\n'.join(clean_lines[context_start:context_end])

            # Permanent-admission exemption: HONEST_OPEN_GAP markers are
            # the project-policy idiom for paper-§8 sorrys (HonestGaps.lean
            # + any future permanent admissions). They document themselves
            # via the docstring + DO NOT DISCHARGE marker, not via the
            # structured SORRY STATUS block. Count separately and skip the
            # field check.
            permanent_context_start = max(0, i - 20)
            permanent_context_end = min(len(clean_lines), i + 20)
            permanent_context = '\n'.join(clean_lines[permanent_context_start:permanent_context_end])
            if re.search(r'HONEST_OPEN_GAP', permanent_context):
                stats['permanent_admission'] += 1
                stats['documented'] += 1
                continue

            has_required = all(
                re.search(rf'--\s*{field}:', context, re.IGNORECASE)
                for field in REQUIRED_FIELDS
            )
            has_recommended = [
                field for field in RECOMMENDED_FIELDS
                if re.search(rf'--\s*{field}:', context, re.IGNORECASE)
            ]

            if has_required and len(has_recommended) >= 2:
                stats['fully_documented'] += 1
                stats['documented'] += 1
            elif has_required:
                stats['partial'] += 1
                stats['documented'] += 1
                missing = [f for f in RECOMMENDED_FIELDS if f not in has_recommended]
                findings.append({
                    'type': 'partial_sorry_doc',
                    'severity': 'low',
                    'file': rel,
                    'line': line_num,
                    'missing': missing,
                })
            else:
                stats['undocumented'] += 1
                findings.append({
                    'type': 'undocumented_sorry',
                    'severity': 'medium',
                    'file': rel,
                    'line': line_num,
                })

    return findings, stats


# ============================================================
# Noncomputable creep audit
# ============================================================

def audit_noncomputable(lean_dir):
    """Check for noncomputable creep in files that should be computable."""
    findings = []
    stats = {
        'computable_files_checked': 0,
        'computable_violations': 0,
    }

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, os.path.join(PROJECT_DIR, 'PhysProof'))

        # Check if this file is in a computable-required directory
        is_computable_required = any(rel.startswith(prefix) for prefix in COMPUTABLE_REQUIRED)
        if not is_computable_required:
            continue

        stats['computable_files_checked'] += 1

        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
                lines = content.split('\n')
        except OSError:
            continue

        for i, line in enumerate(lines):
            stripped = line.strip()
            # Check for noncomputable markers
            if 'noncomputable' in stripped and not stripped.startswith('--'):
                # Check if it's noncomputable section or noncomputable def
                if 'noncomputable section' in stripped:
                    findings.append({
                        'type': 'noncomputable_section_in_computable',
                        'severity': 'critical',
                        'file': os.path.relpath(filepath, PROJECT_DIR),
                        'line': i + 1,
                        'message': f'noncomputable section in computable-required file',
                    })
                    stats['computable_violations'] += 1
                elif re.match(r'\s*noncomputable\s+(def|instance|abbrev)', stripped):
                    findings.append({
                        'type': 'noncomputable_def_in_computable',
                        'severity': 'high',
                        'file': os.path.relpath(filepath, PROJECT_DIR),
                        'line': i + 1,
                        'message': f'noncomputable declaration in computable-required file',
                    })
                    stats['computable_violations'] += 1

    return findings, stats


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(description='Audit sorry docs and noncomputable creep')
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    args = parser.parse_args()

    doc_findings, doc_stats = audit_sorry_docs(LEAN_DIR)
    nc_findings, nc_stats = audit_noncomputable(LEAN_DIR)

    all_findings = doc_findings + nc_findings

    result = {
        'sorry_documentation': doc_stats,
        'noncomputable_creep': nc_stats,
        'total_findings': len(all_findings),
        'findings': all_findings,
    }

    if args.json:
        json.dump(result, sys.stdout, indent=2)
        return

    if args.summary:
        doc_pct = (doc_stats['documented'] / max(doc_stats['total_sorrys'], 1)) * 100
        nc_status = 'clean' if nc_stats['computable_violations'] == 0 else f"{nc_stats['computable_violations']} violations"
        print(f"Docs: {doc_stats['documented']}/{doc_stats['total_sorrys']} sorrys documented "
              f"({doc_pct:.0f}%), {doc_stats['undocumented']} missing | "
              f"Noncomputable: {nc_status}")
        return

    # Full report
    print(f"{'=' * 60}")
    print(f"  Sorry Documentation & Noncomputable Audit")
    print(f"{'=' * 60}\n")

    print(f"### Sorry Documentation\n")
    print(f"  Total sorrys:       {doc_stats['total_sorrys']}")
    print(f"  Fully documented:   {doc_stats['fully_documented']}")
    print(f"  Partially doc'd:    {doc_stats['partial']}")
    print(f"  Permanent (paper-§8): {doc_stats.get('permanent_admission', 0)}")
    print(f"  Undocumented:       {doc_stats['undocumented']}")
    doc_pct = (doc_stats['documented'] / max(doc_stats['total_sorrys'], 1)) * 100
    print(f"  Coverage:           {doc_pct:.0f}%")

    if doc_stats['undocumented'] > 0:
        print(f"\n  Undocumented sorrys (top 15):\n")
        undoc = [f for f in doc_findings if f['type'] == 'undocumented_sorry']
        for f in undoc[:15]:
            print(f"    {f['file']}:{f['line']}")
        if len(undoc) > 15:
            print(f"    ... and {len(undoc) - 15} more")

    print(f"\n### Noncomputable Creep\n")
    print(f"  Computable-required files checked: {nc_stats['computable_files_checked']}")
    print(f"  Violations:                        {nc_stats['computable_violations']}")

    if nc_findings:
        print(f"\n  Violations:\n")
        for f in nc_findings:
            markers = {'critical': '!!!', 'high': '!!', 'medium': '!', 'low': ''}
            m = markers.get(f.get('severity', ''), '')
            print(f"    {m} {f['file']}:{f['line']} — {f['message']}")

    print()


if __name__ == '__main__':
    main()

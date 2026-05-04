#!/usr/bin/env python3
"""
mathlib-gaps.py — Identify and track Mathlib features missing from PhysProof.

The script name is preserved for tooling continuity; the SEMANTICS are
charter-aligned (s397). Each "Mathlib gap" identified by this script is an
**in-house build target** per docs/YANG-MILLS-CONSTRUCTION.md — something
PhysProof commits to constructing in this repository. Mathlib upstreaming is
a possible side effect, never the retirement plan.

Scans Lean source files and .sorry-db for references to missing Mathlib
functionality, categorizes gaps (i.e. in-house build-queue items), and
cross-references which PhysProof sorrys depend on each.

Usage:
  python3 scripts/mathlib-gaps.py               # full report
  python3 scripts/mathlib-gaps.py --summary      # counts only
  python3 scripts/mathlib-gaps.py --json          # machine-readable
  python3 scripts/mathlib-gaps.py --category X    # filter by category
"""

import json
import os
import re
import sys
import argparse
import glob
from collections import defaultdict
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".mathlib-gaps.json")


# ============================================================
# Known gap categories (pre-seeded with known blockers)
# ============================================================

# These are well-known gaps identified across sessions. The scanner
# will also discover new ones from comments.
KNOWN_CATEGORIES = {
    "symmetric_power_inner_product": {
        "description": "InnerProductSpace on SymmetricPower (blocks bosonic Fock space)",
        "mathlib_area": "Mathlib.LinearAlgebra.SymmetricAlgebra",
        "keywords": ["SymmetricPower", "symmetric power", "boson.*inner"],
    },
    "exterior_power_norms": {
        "description": "NormedAddCommGroup on ExteriorAlgebra (blocks fermionic Fock space)",
        "mathlib_area": "Mathlib.LinearAlgebra.ExteriorAlgebra",
        "keywords": ["ExteriorAlgebra", "exterior.*norm", "fermionic.*norm"],
    },
    "trace_class_operators": {
        "description": "Trace class operators, partial trace, trace norm",
        "mathlib_area": "Mathlib.Analysis.Normed.Operator",
        "keywords": ["trace.class", "partial trace", "trace norm", "TraceClass"],
    },
    "compact_operator_spectral": {
        "description": "Spectral theorem for compact operators (eigenvalues/eigenvectors)",
        "mathlib_area": "Mathlib.Analysis.Normed.Operator.Compact",
        "keywords": ["compact.*spectral", "compact.*eigenvalue", "IsCompactOperator.*eigen"],
    },
    "lorentzian_geometry": {
        "description": "Lorentzian manifolds, causal structure, timelike curves",
        "mathlib_area": "(none — not started in Mathlib)",
        "keywords": ["Lorentzian", "lorentzian", "causal.*geometry", "timelike"],
    },
    "pvm_infrastructure": {
        "description": "Projection-valued measures (PVMs) for spectral theory",
        "mathlib_area": "Mathlib.MeasureTheory",
        "keywords": ["PVM", "projection.valued", "spectral.*measure.*Mathlib"],
    },
    "gaussian_measure": {
        "description": "Gaussian measures on Banach/Hilbert spaces",
        "mathlib_area": "Mathlib.Probability",
        "keywords": ["Gaussian.*measure", "gaussian.*measure", "Cameron.Martin"],
    },
    "operator_concavity": {
        "description": "Loewner order, operator monotonicity, operator concavity",
        "mathlib_area": "Mathlib.Analysis.Matrix",
        "keywords": ["Loewner", "operator.*monoton", "operator.*concav"],
    },
    "tempered_growth": {
        "description": "HasTemperateGrowth for Schwartz space functions",
        "mathlib_area": "Mathlib.Analysis.SchwartzSpace",
        "keywords": ["HasTemperateGrowth", "temperate.*growth", "Schwartz.*growth"],
    },
    "simply_connected": {
        "description": "SimplyConnectedSpace for matrix groups (SU(n), Spin(n))",
        "mathlib_area": "Mathlib.Topology.Homotopy",
        "keywords": ["SimplyConnected", "simply.*connected.*matrix", "fundamental.*group"],
    },
    "hilbert_space_tensor": {
        "description": "Tensor products of Hilbert spaces with inner product",
        "mathlib_area": "Mathlib.Analysis.InnerProductSpace",
        "keywords": ["tensor.*Hilbert", "Hilbert.*tensor", "tensor.*inner.*product"],
    },
    "polynomial_root_isolation": {
        "description": "Polynomial root isolation for computable eigenvalues",
        "mathlib_area": "Mathlib.RingTheory.Polynomial",
        "keywords": ["root.*isolation", "polynomial.*root.*bound"],
    },
    "von_neumann_entropy": {
        "description": "Von Neumann entropy, quantum relative entropy",
        "mathlib_area": "(none — needs trace class first)",
        "keywords": ["von Neumann.*entropy", "quantum.*entropy", "S.*tr.*log"],
    },
    "smooth_manifold_lie": {
        "description": "Smooth manifold structure for concrete Lie groups",
        "mathlib_area": "Mathlib.Geometry.Manifold.Instances",
        "keywords": ["smooth.*Lie", "ContMDiff.*Lie", "manifold.*SU", "manifold.*SO"],
    },
}


# ============================================================
# Comment scanning patterns
# ============================================================

# Patterns in source comments that indicate a Mathlib gap
GAP_COMMENT_PATTERNS = [
    # Explicit "Mathlib doesn't have X" / "not in Mathlib"
    re.compile(r'--.*(?:Mathlib\s+(?:doesn.t|does not)\s+have|not\s+(?:yet\s+)?in\s+Mathlib|Mathlib\s+lacks|missing\s+from\s+Mathlib|no\s+Mathlib\s+(?:support|infrastructure))', re.IGNORECASE),
    # "TODO: upstream to Mathlib"
    re.compile(r'--.*(?:TODO|FIXME).*upstream.*Mathlib', re.IGNORECASE),
    # "Needs Mathlib X" / "blocked by Mathlib"
    re.compile(r'--.*(?:needs\s+Mathlib|blocked\s+by\s+Mathlib|Mathlib\s+gap|Mathlib\s+v\d+\.\d+\s+gap)', re.IGNORECASE),
    # "Key Mathlib gaps:"
    re.compile(r'--.*(?:Key\s+)?Mathlib\s+gaps?\s*:', re.IGNORECASE),
    # SORRY STATUS blocks mentioning Mathlib
    re.compile(r'--.*(?:STRATEGY|DEPENDENCIES|BLOCKERS?).*(?:not\s+(?:yet\s+)?in\s+Mathlib|Mathlib\s+(?:lacks|gap|missing))', re.IGNORECASE),
    # diffRationale mentioning Mathlib missing features
    re.compile(r'diffRationale:.*(?:no\s+Mathlib|not\s+(?:yet\s+)?in\s+Mathlib|Mathlib\s+lacks|Mathlib\s+(?:SVD|missing))', re.IGNORECASE),
]

# Pattern to extract what's missing from a gap comment
EXTRACT_GAP_RE = re.compile(
    r'(?:Mathlib\s+(?:doesn.t|does not)\s+have|not\s+(?:yet\s+)?in\s+Mathlib|Mathlib\s+lacks|missing\s+from\s+Mathlib)\s*(.*?)(?:\.|$)',
    re.IGNORECASE
)


# ============================================================
# Source scanning
# ============================================================

def scan_lean_files(lean_dir):
    """Scan all Lean files for Mathlib gap comments."""
    gap_mentions = []  # list of {file, line, comment, context, category}

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                lines = f.readlines()
        except OSError:
            continue

        for i, line in enumerate(lines):
            for pattern in GAP_COMMENT_PATTERNS:
                if pattern.search(line):
                    # Get surrounding context (2 lines before, 2 after)
                    ctx_start = max(0, i - 2)
                    ctx_end = min(len(lines), i + 3)
                    context = ''.join(lines[ctx_start:ctx_end]).strip()

                    # Try to extract what specifically is missing
                    gap_detail = ""
                    m = EXTRACT_GAP_RE.search(line)
                    if m:
                        gap_detail = m.group(1).strip()

                    # Try to categorize
                    category = categorize_gap(line + '\n' + context)

                    # Check for Mathlib PR/issue references
                    pr_ref = extract_pr_reference(context)

                    gap_mentions.append({
                        "file": rel,
                        "line": i + 1,
                        "comment": line.strip(),
                        "context": context[:300],
                        "gap_detail": gap_detail,
                        "category": category,
                        "pr_reference": pr_ref,
                    })
                    break  # Don't double-count the same line

    return gap_mentions


def categorize_gap(text):
    """Try to match text to a known gap category."""
    text_lower = text.lower()
    for cat_id, cat_info in KNOWN_CATEGORIES.items():
        for keyword in cat_info['keywords']:
            if re.search(keyword, text_lower):
                return cat_id
    return "uncategorized"


def extract_pr_reference(text):
    """Extract Mathlib PR or issue references from text."""
    refs = []
    # PR #NNNNN
    for m in re.finditer(r'PR\s*#?(\d{4,6})', text):
        refs.append(f"PR #{m.group(1)}")
    # leanprover-community/mathlib4#NNNNN
    for m in re.finditer(r'mathlib4?#(\d+)', text):
        refs.append(f"mathlib4#{m.group(1)}")
    # GitHub URLs
    for m in re.finditer(r'github\.com/leanprover-community/mathlib4/(?:pull|issues)/(\d+)', text):
        refs.append(f"mathlib4#{m.group(1)}")
    return refs if refs else None


# ============================================================
# sorry-db cross-referencing
# ============================================================

def scan_sorry_db(sorry_db_path):
    """Scan sorry-db for entries blocked by Mathlib gaps."""
    if not os.path.exists(sorry_db_path):
        return []

    with open(sorry_db_path) as f:
        db = json.load(f)

    mathlib_blocked = []
    for sorry in db.get('sorrys', []):
        if sorry.get('status') != 'open':
            continue

        # Check strategy, description, and known_elaborator_errors for Mathlib mentions
        text_fields = [
            sorry.get('strategy', ''),
            sorry.get('description', ''),
            sorry.get('known_elaborator_errors', ''),
            sorry.get('downgrade_strategy', ''),
        ]
        # Also check attempt history
        for attempt in sorry.get('attempt_history', []):
            text_fields.append(attempt.get('reason', ''))
            text_fields.append(attempt.get('strategy', ''))

        combined = ' '.join(text_fields).lower()

        if 'mathlib' in combined:
            category = categorize_gap(combined)
            mathlib_blocked.append({
                "name": sorry.get('decl_name', sorry.get('name', '')),
                "file": sorry.get('file', ''),
                "line": sorry.get('line', 0),
                "category": category,
                "relevant_text": next((t for t in text_fields if 'mathlib' in t.lower()), ''),
            })

    return mathlib_blocked


# ============================================================
# Gap aggregation
# ============================================================

def aggregate_gaps(file_mentions, db_mentions):
    """Aggregate all gap information by category."""
    gaps = {}

    # Initialize known categories
    for cat_id, cat_info in KNOWN_CATEGORIES.items():
        gaps[cat_id] = {
            "id": cat_id,
            "description": cat_info['description'],
            "mathlib_area": cat_info['mathlib_area'],
            "file_mentions": [],
            "blocked_sorrys": [],
            "pr_references": [],
            "workaround": None,
        }

    # Add uncategorized bucket
    gaps["uncategorized"] = {
        "id": "uncategorized",
        "description": "Mathlib gaps not yet categorized",
        "mathlib_area": "(various)",
        "file_mentions": [],
        "blocked_sorrys": [],
        "pr_references": [],
        "workaround": None,
    }

    # File mentions
    for mention in file_mentions:
        cat = mention['category']
        if cat not in gaps:
            gaps[cat] = {
                "id": cat,
                "description": mention.get('gap_detail', 'Uncategorized gap'),
                "mathlib_area": "(unknown)",
                "file_mentions": [],
                "blocked_sorrys": [],
                "pr_references": [],
                "workaround": None,
            }
        gaps[cat]['file_mentions'].append({
            "file": mention['file'],
            "line": mention['line'],
            "comment": mention['comment'][:200],
        })
        if mention.get('pr_reference'):
            for pr in mention['pr_reference']:
                if pr not in gaps[cat]['pr_references']:
                    gaps[cat]['pr_references'].append(pr)

    # DB mentions
    for mention in db_mentions:
        cat = mention['category']
        if cat not in gaps:
            cat = 'uncategorized'
        gaps[cat]['blocked_sorrys'].append({
            "name": mention['name'],
            "file": mention['file'],
            "line": mention['line'],
        })

    # Filter out categories with no mentions at all
    gaps = {k: v for k, v in gaps.items()
            if v['file_mentions'] or v['blocked_sorrys']}

    return gaps


# ============================================================
# Output formatting
# ============================================================

def print_report(gaps):
    """Print human-readable report."""
    total_mentions = sum(len(g['file_mentions']) for g in gaps.values())
    total_blocked = sum(len(g['blocked_sorrys']) for g in gaps.values())
    active_gaps = len(gaps)

    print("Mathlib Gap Report")
    print("=" * 60)
    print(f"  Active gaps:     {active_gaps}")
    print(f"  File mentions:   {total_mentions}")
    print(f"  Blocked sorrys:  {total_blocked}")
    print()

    # Sort by number of blocked sorrys (descending), then file mentions
    sorted_gaps = sorted(gaps.values(),
                         key=lambda g: (len(g['blocked_sorrys']), len(g['file_mentions'])),
                         reverse=True)

    for gap in sorted_gaps:
        blocked_count = len(gap['blocked_sorrys'])
        mention_count = len(gap['file_mentions'])
        pr_info = f" | PRs: {', '.join(gap['pr_references'])}" if gap['pr_references'] else ""

        print(f"[{gap['id']}] {gap['description']}")
        print(f"  Mathlib area: {gap['mathlib_area']}")
        print(f"  {blocked_count} blocked sorrys, {mention_count} file mentions{pr_info}")

        if gap['blocked_sorrys']:
            print("  Blocked sorrys:")
            for s in gap['blocked_sorrys'][:5]:
                print(f"    - {s['name']} ({s['file']}:{s['line']})")
            if len(gap['blocked_sorrys']) > 5:
                print(f"    ... and {len(gap['blocked_sorrys']) - 5} more")

        if gap['file_mentions']:
            print("  Mentioned in:")
            seen_files = set()
            for m in gap['file_mentions']:
                if m['file'] not in seen_files:
                    print(f"    - {m['file']}:{m['line']}")
                    seen_files.add(m['file'])
                    if len(seen_files) >= 5:
                        remaining = len(set(fm['file'] for fm in gap['file_mentions'])) - 5
                        if remaining > 0:
                            print(f"    ... and {remaining} more files")
                        break

        if gap.get('workaround'):
            print(f"  Workaround: {gap['workaround']}")

        print()

    # Summary table
    print("Summary Table")
    print("-" * 60)
    print(f"  {'Category':<35} {'Blocked':>8} {'Mentions':>8}")
    print(f"  {'─' * 35} {'─' * 8} {'─' * 8}")
    for gap in sorted_gaps:
        print(f"  {gap['id']:<35} {len(gap['blocked_sorrys']):>8} {len(gap['file_mentions']):>8}")


def print_summary(gaps):
    """Print one-line summary."""
    total_mentions = sum(len(g['file_mentions']) for g in gaps.values())
    total_blocked = sum(len(g['blocked_sorrys']) for g in gaps.values())
    print(f"In-house build queue (a.k.a. Mathlib-gap categories): {len(gaps)} items, {total_mentions} file mentions, {total_blocked} dependent sorrys")


def save_json(gaps):
    """Save machine-readable results."""
    output = {
        "generated": __import__('datetime').datetime.now().isoformat(),
        "stats": {
            "active_gaps": len(gaps),
            "total_file_mentions": sum(len(g['file_mentions']) for g in gaps.values()),
            "total_blocked_sorrys": sum(len(g['blocked_sorrys']) for g in gaps.values()),
        },
        "gaps": gaps,
    }
    with open(OUTPUT_PATH, 'w') as f:
        json.dump(output, f, indent=2)
    print(f"Saved to {OUTPUT_PATH}", file=sys.stderr)


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Identify and track Mathlib features missing from PhysProof"
    )
    parser.add_argument('--summary', action='store_true',
                        help='Print one-line summary only')
    parser.add_argument('--json', action='store_true',
                        help='Output machine-readable JSON')
    parser.add_argument('--category', default=None,
                        help='Filter by gap category')
    args = parser.parse_args()

    # Scan sources
    file_mentions = scan_lean_files(LEAN_DIR)
    db_mentions = scan_sorry_db(SORRY_DB_PATH)

    # Aggregate
    gaps = aggregate_gaps(file_mentions, db_mentions)

    # Filter by category if requested
    if args.category:
        gaps = {k: v for k, v in gaps.items() if args.category.lower() in k.lower()}

    if args.json:
        save_json(gaps)
        print(json.dumps({
            "active_gaps": len(gaps),
            "total_file_mentions": sum(len(g['file_mentions']) for g in gaps.values()),
            "total_blocked_sorrys": sum(len(g['blocked_sorrys']) for g in gaps.values()),
        }))
    elif args.summary:
        print_summary(gaps)
    else:
        print_report(gaps)
        save_json(gaps)


if __name__ == '__main__':
    main()

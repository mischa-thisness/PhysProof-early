#!/usr/bin/env python3
"""
structure-field-audit.py — Detect True placeholder fields in structures (15th integrity dimension).

Scans Lean structures for fields typed as `True` (or `∀ _, True`) that should carry
real mathematical content. Unlike sorry (which is tracked) or True conclusions (which
are tagged with @[nolint vacuousDecl]), True structure fields are INVISIBLE to all
other integrity checks and silently weaken every theorem that uses the structure.

This is the gap discovered in the session-130 deep audit: smoothness conditions on
Connection, Curvature, and Representations structures were set to `True := trivial`,
making proofs like `horizontalLift_exists` vacuously valid.

Also detects downstream "tainted" proofs — theorems marked done in .sorry-db that
exist in files containing True-field structures.

Usage:
  python3 scripts/structure-field-audit.py               # full report
  python3 scripts/structure-field-audit.py --summary      # counts only
  python3 scripts/structure-field-audit.py --json         # machine-readable
"""

import json
import os
import re
import sys
import argparse
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")

# Files the scanner could not read — surfaced in every output mode so an
# unreadable file is never indistinguishable from a clean one.
FILES_SKIPPED = []

# ============================================================
# Detection patterns
# ============================================================

# Structure field with True type — the primary target
# Matches: `  fieldname : True := trivial`
#          `  fieldname : True`
#          `  fieldname : ∀ (x : T), True := fun _ => trivial`
FIELD_TRUE_RE = re.compile(
    r"^\s+(\w+)\s*:\s*"
    r"(?:∀\s*\([^)]*\)\s*,\s*)?"  # optional ∀ prefix
    r"True\b"
)

# Structure declaration
STRUCT_RE = re.compile(
    r"^(?:\s*@\[.*\]\s*\n)*"
    r"\s*(structure|class)\s+(\S+)",
    re.MULTILINE,
)

# Declaration header (for finding downstream theorems)
DECL_RE = re.compile(
    r"^\s*(noncomputable\s+)?"
    r"(theorem|lemma|def|abbrev|instance)\s+(\S+)"
)


# ============================================================
# Scanner
# ============================================================

def find_enclosing_structure(lines, field_line_idx):
    """Walk backwards from a field to find its enclosing structure name."""
    for i in range(field_line_idx - 1, max(field_line_idx - 50, -1), -1):
        m = re.match(r"\s*(structure|class)\s+(\S+)", lines[i])
        if m:
            return m.group(2)
    return "(unknown)"


def scan_file(filepath):
    """Scan a single Lean file for True placeholder fields.

    Returns list of findings: {file, line, struct_name, field_name, field_text, severity}.
    """
    results = []
    try:
        # errors="replace" so a stray non-UTF8 byte cannot drop a whole
        # file from the audit; OSError is warned, not silently swallowed.
        with open(filepath, "r", encoding="utf-8", errors="replace") as f:
            content = f.read()
    except OSError as e:
        rel = os.path.relpath(filepath, PROJECT_DIR)
        FILES_SKIPPED.append(rel)
        print(f"WARNING: skipped unreadable file {rel}: {e}", file=sys.stderr)
        return results

    lines = content.split("\n")
    rel_path = os.path.relpath(filepath, PROJECT_DIR)

    for i, line in enumerate(lines):
        # Skip comments
        stripped = line.strip()
        if stripped.startswith("--") or stripped.startswith("/-"):
            continue

        m = FIELD_TRUE_RE.match(line)
        if not m:
            continue

        field_name = m.group(1)

        # Skip if the line is a comment about True (not actual code)
        code_part = line.split("--")[0]  # strip inline comment
        if "True" not in code_part:
            continue

        struct_name = find_enclosing_structure(lines, i)

        # Classify severity based on what the field represents
        severity = "high"
        field_lower = field_name.lower()
        # Smoothness fields are critical — they affect the entire geometry stack
        if field_lower in ("smooth", "is_horizontal", "is_smooth"):
            severity = "critical"
        # Characteristic functions / defining properties
        elif "char" in field_lower or "defining" in field_lower:
            severity = "critical"
        # Kraft inequality, conservation laws
        elif "inequality" in field_lower or "conservation" in field_lower:
            severity = "high"
        # Generic placeholder
        elif field_lower in ("retains_ability",):
            severity = "medium"

        results.append({
            "file": rel_path,
            "line": i + 1,
            "struct_name": struct_name,
            "field_name": field_name,
            "field_text": stripped[:120],
            "severity": severity,
        })

    return results


def scan_all():
    """Scan all Lean files."""
    all_results = []
    for root, _dirs, files in os.walk(LEAN_DIR):
        for fname in sorted(files):
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            all_results.extend(scan_file(fpath))
    return all_results


def count_tainted_done(results):
    """Count how many done sorrys are in files with True-field structures."""
    if not os.path.isfile(SORRY_DB_PATH):
        return 0, []

    with open(SORRY_DB_PATH) as f:
        db = json.load(f)

    affected_files = {r["file"] for r in results}
    tainted = []

    for entry in db.get("sorrys", []):
        if entry.get("status") == "done" and entry.get("file") in affected_files:
            tainted.append(entry)

    return len(tainted), tainted


# ============================================================
# Output
# ============================================================

SEVERITY_COLORS = {
    "critical": "\033[1;31m",
    "high": "\033[31m",
    "medium": "\033[33m",
    "low": "\033[36m",
}
RESET = "\033[0m"


def print_report(results):
    """Print human-readable report."""
    if not results:
        print("No True placeholder structure fields found.")
        return

    by_severity = {}
    for r in results:
        sev = r["severity"]
        if sev not in by_severity:
            by_severity[sev] = []
        by_severity[sev].append(r)

    print(f"\n{'='*70}")
    print(f"  STRUCTURE FIELD AUDIT — {len(results)} True placeholder fields")
    print(f"{'='*70}\n")

    for severity in ["critical", "high", "medium", "low"]:
        group = by_severity.get(severity, [])
        if not group:
            continue
        color = SEVERITY_COLORS.get(severity, "")
        print(f"  {color}[{severity.upper()}]{RESET} Fields that weaken downstream theorems")
        print(f"  {'-'*60}")
        for r in sorted(group, key=lambda x: (x["file"], x["line"])):
            print(f"  {color}{severity.upper():8s}{RESET} "
                  f"{r['file']}:{r['line']}  "
                  f"{r['struct_name']}.{r['field_name']}  "
                  f"({r['field_text'][:80]})")
        print()

    # Tainted done count
    tainted_count, _ = count_tainted_done(results)
    if tainted_count > 0:
        print(f"  \033[1;33mWARNING: {tainted_count} 'done' proofs are in files with "
              f"True placeholder fields.\033[0m")
        print(f"  These proofs may be vacuously valid due to weakened structure conditions.")
        print()

    print(f"{'='*70}")
    counts = {s: len(g) for s, g in by_severity.items()}
    print(f"  Summary: "
          f"{counts.get('critical', 0)} critical, "
          f"{counts.get('high', 0)} high, "
          f"{counts.get('medium', 0)} medium, "
          f"{counts.get('low', 0)} low")
    if tainted_count > 0:
        print(f"  Tainted done proofs: {tainted_count}")
    print(f"{'='*70}\n")


def print_summary(results):
    """Print counts only."""
    by_severity = {}
    for r in results:
        sev = r["severity"]
        by_severity[sev] = by_severity.get(sev, 0) + 1

    tainted_count, _ = count_tainted_done(results)

    parts = []
    for sev in ["critical", "high", "medium", "low"]:
        if sev in by_severity:
            parts.append(f"{by_severity[sev]} {sev}")

    print(f"Structure fields: {len(results)} True placeholders "
          f"({', '.join(parts)})"
          + (f", {tainted_count} tainted done" if tainted_count else "")
          + (f", {len(FILES_SKIPPED)} files skipped" if FILES_SKIPPED else ""))


def print_json(results):
    """Print machine-readable JSON."""
    tainted_count, tainted = count_tainted_done(results)
    output = {
        "total": len(results),
        "by_severity": {},
        "tainted_done_count": tainted_count,
        "files_skipped": FILES_SKIPPED,
        "findings": results,
    }
    for r in results:
        sev = r["severity"]
        output["by_severity"][sev] = output["by_severity"].get(sev, 0) + 1
    json.dump(output, sys.stdout, indent=2)
    print()


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Detect True placeholder fields in Lean structures (15th integrity dimension)"
    )
    parser.add_argument("--json", action="store_true", help="Machine-readable JSON output")
    parser.add_argument("--summary", action="store_true", help="Print counts only")
    parser.add_argument("--file", type=str, default=None, help="Scan a single file")
    args = parser.parse_args()

    if args.file:
        fpath = args.file
        if not os.path.isabs(fpath):
            fpath = os.path.join(PROJECT_DIR, fpath)
        results = scan_file(fpath)
    else:
        results = scan_all()

    if args.json:
        print_json(results)
    elif args.summary:
        print_summary(results)
    else:
        print_report(results)

    has_serious = any(r["severity"] in ("critical", "high") for r in results)
    return 1 if has_serious else 0


if __name__ == "__main__":
    sys.exit(main())

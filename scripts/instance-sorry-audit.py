#!/usr/bin/env python3
"""
instance-sorry-audit.py — Detect sorry'd typeclass instances (17th integrity dimension).

Typeclass instances with sorry'd fields are the most dangerous form of axiom contagion:
Lean's typeclass resolution silently brings them in, so downstream code shows NO sorry
but depends on unproved axioms.

This is different from axiom-contagion.py (which tracks sorry'd `def` values):
- axiom-contagion.py: sorry'd *definitions* whose VALUES propagate
- instance-sorry-audit.py: sorry'd *instances* whose FIELDS propagate via typeclass resolution

Example: `instance : InnerProductSpace ℂ X where inner := sorry; ...`
makes every downstream use of `⟪·, ·⟫` on X silently axiom-contaminated.

Usage:
  python3 scripts/instance-sorry-audit.py               # full report
  python3 scripts/instance-sorry-audit.py --summary      # counts only
  python3 scripts/instance-sorry-audit.py --json         # machine-readable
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

# ============================================================
# Detection
# ============================================================

# Instance declaration
INSTANCE_RE = re.compile(
    r"^\s*(noncomputable\s+)?"
    r"instance\s+(\S+)"
)

# Instance with := sorry (entire body sorry'd)
INSTANCE_SORRY_RE = re.compile(
    r"^\s*(noncomputable\s+)?instance\s+\S+.*:=\s*sorry\s*$"
)

# Instance with := by ... sorry
INSTANCE_BY_SORRY_RE = re.compile(
    r"^\s*(noncomputable\s+)?instance\s+\S+.*:=\s*by\s*$"
)

# Field assignment with sorry in a where block
FIELD_SORRY_RE = re.compile(
    r"^\s+(\w+)\s*:=\s*sorry"
)

# Structure/class construction with sorry fields
# Matches patterns like `{ field1 := val, field2 := sorry }`
INLINE_SORRY_RE = re.compile(
    r"(\w+)\s*:=\s*sorry"
)


def scan_file(filepath):
    """Scan a Lean file for sorry'd typeclass instances.

    Returns list of {file, line, instance_name, typeclass, sorry_fields, total_fields, severity}.
    """
    results = []
    try:
        with open(filepath, "r") as f:
            content = f.read()
    except (OSError, UnicodeDecodeError):
        return results

    lines = content.split("\n")
    rel_path = os.path.relpath(filepath, PROJECT_DIR)

    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        # Skip comments
        if stripped.startswith("--") or stripped.startswith("/-"):
            i += 1
            continue

        # Look for instance declarations
        m = INSTANCE_RE.match(line)
        if not m:
            i += 1
            continue

        instance_name = m.group(2)

        # Extract the typeclass being instantiated
        # Pattern: instance Name ... : TypeClass Type1 Type2 ...
        sig_text = stripped
        j = i
        while j < min(i + 15, len(lines)):
            sig_text = " ".join(lines[k].strip() for k in range(i, j + 1))
            if ":=" in sig_text or "where" in sig_text:
                break
            j += 1

        # Extract typeclass name from signature
        typeclass = "(unknown)"
        tc_match = re.search(r":\s*(\w+(?:\.\w+)*)\s", sig_text)
        if tc_match:
            typeclass = tc_match.group(1)

        # Check for := sorry (entire instance sorry'd)
        if re.search(r":=\s*sorry\s*$", sig_text):
            results.append({
                "file": rel_path,
                "line": i + 1,
                "instance_name": instance_name,
                "typeclass": typeclass,
                "sorry_fields": ["(entire instance)"],
                "total_fields": 1,
                "sorry_count": 1,
                "severity": "critical",
            })
            i = j + 1
            continue

        # Check for sorry'd fields in where/by block
        sorry_fields = []
        total_fields = 0
        k = j + 1
        while k < min(j + 80, len(lines)):
            fline = lines[k].strip()

            # Stop at next top-level declaration
            if (re.match(r"^(noncomputable\s+)?(theorem|lemma|def|abbrev|instance|structure|class|section|end|namespace)\s", fline)
                    and not fline.startswith("--")):
                break

            # Count field assignments
            if re.match(r"\w+\s*:=", fline) and not fline.startswith("--"):
                total_fields += 1
                if "sorry" in fline:
                    field_name = re.match(r"(\w+)", fline)
                    if field_name:
                        sorry_fields.append(field_name.group(1))

            # Also check for sorry on its own line after a field type
            if fline == "sorry" or fline.startswith("sorry --"):
                # This is likely a field proof that's sorry'd
                # Look back for the field name
                for lookback in range(1, 4):
                    if k - lookback >= 0:
                        prev = lines[k - lookback].strip()
                        fm = re.match(r"(\w+)\s*:=\s*by\s*$", prev)
                        if fm:
                            sorry_fields.append(fm.group(1))
                            break

            k += 1

        if sorry_fields:
            # Severity based on how many fields and which typeclass
            if len(sorry_fields) >= 3:
                severity = "critical"
            elif typeclass in ("InnerProductSpace", "NormedAddCommGroup",
                              "CompleteSpace", "MeasurableSpace",
                              "TopologicalSpace", "MetricSpace"):
                severity = "critical"
            elif len(sorry_fields) >= 1:
                severity = "high"
            else:
                severity = "medium"

            results.append({
                "file": rel_path,
                "line": i + 1,
                "instance_name": instance_name,
                "typeclass": typeclass,
                "sorry_fields": sorry_fields,
                "total_fields": max(total_fields, len(sorry_fields)),
                "sorry_count": len(sorry_fields),
                "severity": severity,
            })

        i = max(i + 1, k)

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
    if not results:
        print("No sorry'd typeclass instances found.")
        return

    by_severity = {}
    for r in results:
        sev = r["severity"]
        if sev not in by_severity:
            by_severity[sev] = []
        by_severity[sev].append(r)

    total_sorry_fields = sum(r["sorry_count"] for r in results)

    print(f"\n{'='*70}")
    print(f"  INSTANCE SORRY AUDIT — {len(results)} instances, "
          f"{total_sorry_fields} sorry'd fields")
    print(f"{'='*70}\n")

    for severity in ["critical", "high", "medium", "low"]:
        group = by_severity.get(severity, [])
        if not group:
            continue
        color = SEVERITY_COLORS.get(severity, "")
        print(f"  {color}[{severity.upper()}]{RESET} Sorry'd typeclass instances "
              f"(silent axiom contagion via resolution)")
        print(f"  {'-'*60}")
        for r in sorted(group, key=lambda x: (x["file"], x["line"])):
            fields_str = ", ".join(r["sorry_fields"][:5])
            if len(r["sorry_fields"]) > 5:
                fields_str += f", +{len(r['sorry_fields'])-5} more"
            print(f"  {color}{severity.upper():8s}{RESET} "
                  f"{r['file']}:{r['line']}  "
                  f"{r['instance_name']}  "
                  f"[{r['typeclass']}] "
                  f"({r['sorry_count']}/{r['total_fields']} fields sorry: {fields_str})")
        print()

    # Contagion warning
    critical_instances = by_severity.get("critical", [])
    if critical_instances:
        print(f"  \033[1;31mDANGER: {len(critical_instances)} critical instances "
              f"poison downstream via silent typeclass resolution.\033[0m")
        print(f"  Any code using these types silently inherits unproved axioms.")
        print()

    print(f"{'='*70}")
    counts = {s: len(g) for s, g in by_severity.items()}
    print(f"  Summary: "
          f"{counts.get('critical', 0)} critical, "
          f"{counts.get('high', 0)} high, "
          f"{counts.get('medium', 0)} medium, "
          f"{counts.get('low', 0)} low")
    print(f"  Total sorry'd fields in instances: {total_sorry_fields}")
    print(f"{'='*70}\n")


def print_summary(results):
    by_severity = {}
    for r in results:
        sev = r["severity"]
        by_severity[sev] = by_severity.get(sev, 0) + 1

    total_fields = sum(r["sorry_count"] for r in results)

    parts = []
    for sev in ["critical", "high", "medium", "low"]:
        if sev in by_severity:
            parts.append(f"{by_severity[sev]} {sev}")

    print(f"Instance sorrys: {len(results)} instances, "
          f"{total_fields} sorry'd fields "
          f"({', '.join(parts)})")


def print_json(results):
    output = {
        "total_instances": len(results),
        "total_sorry_fields": sum(r["sorry_count"] for r in results),
        "by_severity": {},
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
        description="Detect sorry'd typeclass instances (17th integrity dimension)"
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

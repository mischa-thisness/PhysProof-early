#!/usr/bin/env python3
"""
detect-vacuous.py — Detect vacuous theorem statements in PhysProof.

Scans Lean files for theorem/def statements with vacuous proof obligations:
  - Conclusions that are just `True` (trivially provable by `trivial`)
  - Existentials with `True` body: `∃ x, True` or `∃! x, True`
  - Structure fields typed as `True` (placeholder axioms)

These indicate theorems that typecheck but have no real mathematical content.
A sorry on `∃! E, True` is NOT the spectral theorem — it's just `⟨default, trivial⟩`.

Usage:
  python3 scripts/detect-vacuous.py               # scan and report
  python3 scripts/detect-vacuous.py --update-db    # also tag .sorry-db entries
  python3 scripts/detect-vacuous.py --fix          # also add AUDIT comments to .lean files
  python3 scripts/detect-vacuous.py --json         # machine-readable output
  python3 scripts/detect-vacuous.py --summary      # counts only
"""

import json
import os
import re
import sys
import argparse
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")

# ============================================================
# Vacuous pattern definitions
# ============================================================

# Patterns we detect (ordered by severity):
#
# 1. CONCLUSION_TRUE: The theorem's conclusion is literally `True`
#    e.g., `theorem foo : True := by`
#    e.g., `theorem bar (x : ℕ) : True := by`
#
# 2. EXISTS_TRUE: Existential with True body
#    e.g., `∃ E : SpectralMeasure, True`
#    e.g., `∃! Φ : Equiv ..., True`
#    e.g., `∃ Δ : ℝ, 0 < Δ ∧ True`  (partially vacuous)
#
# 3. FIELD_TRUE: Structure field typed as True (placeholder axiom)
#    e.g., `covariance : True := trivial`
#    e.g., `smooth : True := trivial`

VACUOUS_PATTERNS = {
    "conclusion_true": {
        "description": "Conclusion is literally True (no mathematical content)",
        "severity": "high",
    },
    "exists_true": {
        "description": "Existential with True body (witness exists trivially)",
        "severity": "high",
    },
    "reflexive_relation": {
        "description": "Conclusion is a reflexive relation on identical sides "
                       "(a = a / a ≤ a / a ⊆ a / a ↔ a) — provable by "
                       "reflexivity, no content (s579 n≤n class)",
        "severity": "high",
    },
    "exists_unique_true": {
        "description": "Unique-existential with True body (uniqueness is vacuous)",
        "severity": "critical",
    },
    "partial_true": {
        "description": "Conclusion contains True as a conjunct (partially vacuous)",
        "severity": "medium",
    },
    "field_true": {
        "description": "Structure field typed as True (placeholder axiom)",
        "severity": "medium",
    },
    "def_true": {
        "description": "Definition whose type/body is True (no content)",
        "severity": "low",
    },
}


# ============================================================
# Lean file scanner
# ============================================================

# Regex for declaration headers — canonical regex from _lean_decl_re
# (handles private/protected/noncomputable/… modifiers and same-line @[…]
# attributes; the old in-file copy missed every `private theorem` —
# e.g. the in-tree fixture `private theorem _anv_vacuous_true`).
DECL_RE = decl_re(
    "theorem", "lemma", "def", "abbrev", "instance", "structure", "class"
)

# Regex for structure field with True type
FIELD_TRUE_RE = re.compile(
    r"^\s+(\w+)\s*:\s*True\s*:=\s*trivial"
)


def extract_decl_type_region(lines, start_idx):
    """Extract the type signature region of a declaration starting at start_idx.

    Returns (signature_text, body_start_line) where signature_text is everything
    from the declaration keyword through the `:= by` or `:= sorry` or `where`.
    """
    sig_lines = []
    i = start_idx
    while i < min(start_idx + 30, len(lines)):
        line = lines[i]
        sig_lines.append(line)
        stripped = line.strip()
        # Check for body start markers
        if ":= by" in stripped or stripped.endswith(":=") or stripped.endswith("by"):
            break
        # `:= do` also opens a body (s938). Without this stop a `def … := do`
        # read up to 30 lines past its signature, and the elaboration-time test
        # data after `hasTrueExistsBody` in Linter.lean (`∃ _ : Nat, True`) was
        # reported as that definition's vacuous statement.
        if ":= do" in stripped:
            break
        if stripped == "where":
            break
        if stripped == "sorry":
            break
        # Stop if we hit another declaration
        if i > start_idx and DECL_RE.match(stripped):
            sig_lines.pop()  # Don't include the next decl
            break
        i += 1
    return "\n".join(sig_lines), i


def classify_vacuous(sig_text, kind):
    """Classify what kind of vacuous pattern a signature exhibits.

    Returns a list of (pattern_name, detail_string) tuples.
    """
    findings = []

    # Normalize: strip block comments (same-shape whitespace so line
    # numbers stay stable), strip `-- ...` line comments, collapse
    # whitespace. Block-comment stripping matters because docstrings /
    # inline comments can legitimately mention `∃ f, True` in prose
    # without the theorem signature itself being vacuous.
    def _strip_block_comments(s: str) -> str:
        out: list[str] = []
        i = 0
        depth = 0
        while i < len(s):
            if depth == 0 and s[i:i+2] == "/-":
                depth = 1
                i += 2
                continue
            if depth > 0 and s[i:i+2] == "/-":
                depth += 1
                i += 2
                continue
            if depth > 0 and s[i:i+2] == "-/":
                depth -= 1
                i += 2
                continue
            if depth > 0:
                out.append(" " if s[i] != "\n" else "\n")
            else:
                out.append(s[i])
            i += 1
        return "".join(out)

    clean = _strip_block_comments(sig_text)
    clean = re.sub(r"--.*$", "", clean, flags=re.MULTILINE)
    clean = re.sub(r"\s+", " ", clean).strip()

    # Check for `∃! ... , True`
    if re.search(r"∃!\s*[^,]+,\s*True\b", clean):
        detail = re.search(r"(∃!\s*[^,]+,\s*True)", clean).group(1).strip()
        findings.append(("exists_unique_true", detail))

    # Check for `∃ ... , True` (but not ∃!)
    elif re.search(r"∃\s+[^!][^,]*,\s*True\b", clean):
        detail = re.search(r"(∃\s+[^!][^,]*,\s*True)", clean).group(1).strip()
        findings.append(("exists_true", detail))

    # Check for `∧ True` or `True ∧` (partially vacuous)
    if re.search(r"∧\s*True\b", clean) or re.search(r"\bTrue\s*∧", clean):
        if not any(f[0] in ("exists_true", "exists_unique_true") for f in findings):
            findings.append(("partial_true", "conjunct is True"))

    # Check for conclusion being literally `: True :=` or ending in `: True`
    # This handles `theorem foo ... : True := by`
    # and also `def bar : True := by`
    if re.search(r":\s*True\s*:=", clean):
        if kind in ("theorem", "lemma"):
            findings.append(("conclusion_true", "conclusion is True"))
        elif kind in ("def", "abbrev"):
            findings.append(("def_true", "definition body is True"))

    # Also catch multiline: last type component before `:= by` is `True`
    # e.g., `theorem foo (x : A) :\n    True := by`
    parts = clean.split(":=")
    if len(parts) >= 2:
        type_part = parts[0].strip()
        # Get the text after the last `:` that's not inside parens/brackets
        colon_parts = type_part.rsplit(":", 1)
        if len(colon_parts) == 2:
            conclusion = colon_parts[1].strip()
            if conclusion == "True" or conclusion.endswith(" True"):
                if kind in ("theorem", "lemma") and not findings:
                    findings.append(("conclusion_true", "conclusion is True"))

    # Reflexive relation on identical sides: `X R X` for R in {↔, =, ≤, ≥, ⊆, ∣}.
    # The s579 `n ≤ n := le_refl _` class — provable by reflexivity, no content.
    # Conservative offline twin of the Lean `assert_not_vacuous` command
    # (PhysProof/Util/AssertNotVacuous.lean, which is exact + defeq-aware): only
    # fires when the WHOLE conclusion splits into exactly two *identical* sides
    # around a single relation operator, so `n ≤ n + 1`, `1 + 1 = 2`, and any
    # compound conclusion are never flagged. `<` / `≠` / `⊂` are excluded (those
    # are FALSE on identical sides, a separate concern — not vacuous).
    if kind in ("theorem", "lemma") and not findings:
        concl = None
        rparts = clean.split(":=")
        if len(rparts) >= 2:
            tp = rparts[0].strip().rsplit(":", 1)
            if len(tp) == 2:
                concl = tp[1].strip()
        if concl:
            # Check ↔ first so `(a = b) ↔ (a = b)` is matched as Iff, not mis-split on `=`.
            for relop in ("↔", "=", "≤", "≥", "⊆", "∣"):
                sides = concl.split(f" {relop} ")
                if len(sides) == 2:
                    lhs, rhs = sides[0].strip(), sides[1].strip()
                    if lhs and lhs == rhs:
                        findings.append(("reflexive_relation", f"{lhs} {relop} {lhs}"))
                    break

    return findings


def scan_file(filepath):
    """Scan a single Lean file for vacuous patterns.

    Returns list of {file, line, decl_name, kind, pattern, detail, severity, sig_text}.
    """
    results = []
    try:
        # errors="replace" so a stray non-UTF8 byte cannot drop a whole
        # file from the scan; OSError is warned, not silently swallowed.
        with open(filepath, "r", encoding="utf-8", errors="replace") as f:
            content = f.read()
    except OSError as e:
        rel = os.path.relpath(filepath, PROJECT_DIR)
        print(f"WARNING: skipped unreadable file {rel}: {e}", file=sys.stderr)
        return results

    lines = content.split("\n")
    rel_path = os.path.relpath(filepath, PROJECT_DIR)

    for i, line in enumerate(lines):
        # Check structure fields
        fm = FIELD_TRUE_RE.match(line)
        if fm:
            field_name = fm.group(1)
            results.append({
                "file": rel_path,
                "line": i + 1,
                "decl_name": field_name,
                "kind": "field",
                "pattern": "field_true",
                "detail": f"{field_name} : True := trivial",
                "severity": VACUOUS_PATTERNS["field_true"]["severity"],
                "sig_text": line.strip(),
            })
            continue

        # Check declarations
        dm = DECL_RE.match(line)
        if not dm:
            continue

        kind = dm.group("kind")
        name = dm.group("name")

        sig_text, _body_start = extract_decl_type_region(lines, i)
        findings = classify_vacuous(sig_text, kind)

        # Respect an explicit `@[nolint synTaut]` acknowledgment for the
        # reflexive-relation pattern: that attribute is the author's
        # build-enforced acknowledgment to Mathlib's compile-time syntactic-
        # tautology linter, so this offline census-twin should not re-flag it.
        # We still catch *un*-acknowledged reflexive vacuity (the value), and the
        # Lean `assert_not_vacuous` capstone-lock cannot be nolinted away.
        nolint_synTaut = any(
            "nolint synTaut" in lines[j]
            for j in range(max(0, i - 4), i + 1)
        )
        if nolint_synTaut:
            findings = [f for f in findings if f[0] != "reflexive_relation"]

        # Respect an explicit `vacuous-by-design` acknowledgment for ALL
        # patterns (s648): deliberate negative-test fixtures (e.g. the
        # `_anv_*` vectors in Util/AssertNotVacuous.lean, which exist so the
        # `assert_not_vacuous` command has in-tree statements it must FIRE
        # on) are vacuous on purpose and self-documented. The marker is the
        # author's in-source acknowledgment, same philosophy as the synTaut
        # nolint above; un-acknowledged vacuity is still flagged, and the
        # Lean `assert_not_vacuous` capstone-lock cannot be marked away.
        if any(
            "vacuous-by-design" in lines[j]
            for j in range(max(0, i - 4), i + 1)
        ):
            findings = []

        for pattern_name, detail in findings:
            pinfo = VACUOUS_PATTERNS[pattern_name]
            results.append({
                "file": rel_path,
                "line": i + 1,
                "decl_name": name,
                "kind": kind,
                "pattern": pattern_name,
                "detail": detail,
                "severity": pinfo["severity"],
                "sig_text": sig_text.strip().split("\n")[0][:120],
            })

    return results


def scan_all(scan_root=None):
    """Scan all Lean files under scan_root (defaults to PhysProof's LEAN_DIR)."""
    all_results = []
    root_dir = scan_root if scan_root else LEAN_DIR
    for root, _dirs, files in os.walk(root_dir):
        for fname in sorted(files):
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            all_results.extend(scan_file(fpath))
    return all_results


# ============================================================
# Sorry-db integration
# ============================================================

def load_sorry_db():
    if not os.path.isfile(SORRY_DB_PATH):
        return None
    with open(SORRY_DB_PATH) as f:
        return json.load(f)


def save_sorry_db(db):
    with tempfile.NamedTemporaryFile("w", dir=PROJECT_DIR, suffix=".sorry-db.tmp",
                                     delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, SORRY_DB_PATH)


def update_sorry_db(results):
    """Tag matching .sorry-db entries with "vacuous": true."""
    db = load_sorry_db()
    if not db:
        print("WARNING: No .sorry-db found, skipping DB update.", file=sys.stderr)
        return 0

    # Build lookup: (file, decl_name) -> list of patterns
    vacuous_map = {}
    for r in results:
        key = (r["file"], r["decl_name"])
        if key not in vacuous_map:
            vacuous_map[key] = []
        vacuous_map[key].append(r["pattern"])

    updated = 0
    for entry in db.get("sorrys", []):
        efile = entry.get("file", "")
        ename = entry.get("decl_name", "")

        # Try exact match
        key = (efile, ename)
        if key not in vacuous_map:
            # Try matching just the decl_name (sorry-db sometimes has short names)
            for (f, n), patterns in vacuous_map.items():
                if n == ename or ename.endswith("." + n) or n.endswith("." + ename):
                    if f == efile:
                        key = (f, n)
                        break

        if key in vacuous_map:
            patterns = vacuous_map[key]
            was_vacuous = entry.get("vacuous", False)
            entry["vacuous"] = True
            entry["vacuous_patterns"] = patterns
            if not was_vacuous:
                updated += 1

    save_sorry_db(db)
    return updated


# ============================================================
# Lean source annotation (--fix)
# ============================================================

AUDIT_COMMENT = "-- AUDIT: vacuous — conclusion has no mathematical content"


def fix_lean_files(results):
    """Add AUDIT comments to Lean source files with vacuous declarations."""
    # Group results by file
    by_file = {}
    for r in results:
        fpath = os.path.join(PROJECT_DIR, r["file"])
        if fpath not in by_file:
            by_file[fpath] = []
        by_file[fpath].append(r)

    files_modified = 0
    for fpath, file_results in sorted(by_file.items()):
        try:
            with open(fpath, "r") as f:
                lines = f.readlines()
        except OSError:
            continue

        modified = False
        # Process in reverse order so line numbers stay valid
        for r in sorted(file_results, key=lambda x: x["line"], reverse=True):
            line_idx = r["line"] - 1
            if line_idx >= len(lines):
                continue

            pattern = r["pattern"]
            detail = r["detail"]
            severity = r["severity"]

            # Build the audit comment
            comment = f"  -- AUDIT: vacuous {pattern} ({severity}) — {detail}\n"

            # Check if there's already an AUDIT comment nearby
            already_annotated = False
            for check_idx in range(max(0, line_idx - 2), min(len(lines), line_idx + 3)):
                if "-- AUDIT: vacuous" in lines[check_idx]:
                    already_annotated = True
                    break

            if not already_annotated:
                # Insert audit comment after the declaration line
                lines.insert(line_idx + 1, comment)
                modified = True

        if modified:
            with open(fpath, "w") as f:
                f.writelines(lines)
            files_modified += 1

    return files_modified


# ============================================================
# Output formatting
# ============================================================

SEVERITY_COLORS = {
    "critical": "\033[1;31m",   # bold red
    "high":     "\033[31m",     # red
    "medium":   "\033[33m",     # yellow
    "low":      "\033[36m",     # cyan
}
RESET = "\033[0m"
BOLD = "\033[1m"


def format_result(r, use_color=True):
    """Format a single result for terminal output."""
    sev = r["severity"]
    if use_color and sys.stdout.isatty():
        color = SEVERITY_COLORS.get(sev, "")
        return (
            f"  {color}{sev.upper():8s}{RESET} "
            f"{r['file']}:{r['line']}  "
            f"{BOLD}{r['decl_name']}{RESET}  "
            f"({r['pattern']}: {r['detail']})"
        )
    else:
        return (
            f"  {sev.upper():8s} "
            f"{r['file']}:{r['line']}  "
            f"{r['decl_name']}  "
            f"({r['pattern']}: {r['detail']})"
        )


def print_report(results):
    """Print a human-readable report."""
    if not results:
        print("No vacuous declarations found.")
        return

    # Group by severity
    by_severity = {}
    for r in results:
        sev = r["severity"]
        if sev not in by_severity:
            by_severity[sev] = []
        by_severity[sev].append(r)

    print(f"\n{'='*70}")
    print(f"  VACUOUS DECLARATION AUDIT — {len(results)} findings")
    print(f"{'='*70}\n")

    for severity in ["critical", "high", "medium", "low"]:
        group = by_severity.get(severity, [])
        if not group:
            continue
        desc = {
            "critical": "Vacuous uniqueness / existence (no mathematical content at all)",
            "high": "Conclusion is True or existential with True body",
            "medium": "Partially vacuous or placeholder fields",
            "low": "Definitions returning True (TODO placeholders)",
        }[severity]
        print(f"  [{severity.upper()}] {desc}")
        print(f"  {'-'*60}")
        for r in sorted(group, key=lambda x: (x["file"], x["line"])):
            print(format_result(r))
        print()

    # Summary
    print(f"{'='*70}")
    print(f"  Summary: "
          f"{len(by_severity.get('critical', []))} critical, "
          f"{len(by_severity.get('high', []))} high, "
          f"{len(by_severity.get('medium', []))} medium, "
          f"{len(by_severity.get('low', []))} low")

    # Count how many are in sorry-db as "done"
    db = load_sorry_db()
    if db:
        done_vacuous = 0
        for r in results:
            for entry in db.get("sorrys", []):
                if (entry.get("file") == r["file"] and
                    entry.get("decl_name") == r["decl_name"] and
                    entry.get("status") == "done"):
                    done_vacuous += 1
                    break
        if done_vacuous > 0:
            print(f"\n  WARNING: {done_vacuous} vacuous declarations are marked "
                  f"'done' in .sorry-db")
            print(f"           These should not count as real proof progress.")

    print(f"{'='*70}\n")


def print_summary(results):
    """Print counts only."""
    by_severity = {}
    for r in results:
        sev = r["severity"]
        by_severity[sev] = by_severity.get(sev, 0) + 1

    by_pattern = {}
    for r in results:
        p = r["pattern"]
        by_pattern[p] = by_pattern.get(p, 0) + 1

    print(f"Vacuous declarations: {len(results)}")
    for sev in ["critical", "high", "medium", "low"]:
        if sev in by_severity:
            print(f"  {sev}: {by_severity[sev]}")
    print()
    for p in sorted(by_pattern, key=lambda x: -by_pattern[x]):
        print(f"  {p}: {by_pattern[p]}")


def print_json(results):
    """Print machine-readable JSON output."""
    output = {
        "total": len(results),
        "by_severity": {},
        "by_pattern": {},
        "findings": results,
    }
    for r in results:
        sev = r["severity"]
        output["by_severity"][sev] = output["by_severity"].get(sev, 0) + 1
        p = r["pattern"]
        output["by_pattern"][p] = output["by_pattern"].get(p, 0) + 1
    json.dump(output, sys.stdout, indent=2)
    print()


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Detect vacuous theorem statements in PhysProof Lean files"
    )
    parser.add_argument("--update-db", action="store_true",
                        help="Tag .sorry-db entries with 'vacuous': true")
    parser.add_argument("--fix", action="store_true",
                        help="Add '-- AUDIT: vacuous' comments to Lean source")
    parser.add_argument("--json", action="store_true",
                        help="Machine-readable JSON output")
    parser.add_argument("--summary", action="store_true",
                        help="Print counts only")
    parser.add_argument("--file", type=str, default=None,
                        help="Scan a single file instead of all")
    parser.add_argument("--root", type=str, default=None,
                        help="Override Lean source root (use for adversarial "
                             "self-test against tests/honesty-fraud-corpus/; "
                             "implies --update-db is skipped)")
    args = parser.parse_args()

    # Scan
    if args.file:
        fpath = args.file
        if not os.path.isabs(fpath):
            fpath = os.path.join(PROJECT_DIR, fpath)
        results = scan_file(fpath)
    else:
        results = scan_all(scan_root=args.root)

    # Output
    if args.json:
        print_json(results)
    elif args.summary:
        print_summary(results)
    else:
        print_report(results)

    # Update sorry-db (skip when --root overrides scan: corpus is not in .sorry-db)
    if args.update_db and not args.root:
        n = update_sorry_db(results)
        print(f"Updated {n} .sorry-db entries with vacuous flag.")

    # Fix Lean files (skip when --root overrides scan: corpus is read-only)
    if args.fix and not args.root:
        n = fix_lean_files(results)
        print(f"Annotated {n} Lean files with AUDIT comments.")

    # Exit with non-zero if critical or high findings exist
    has_serious = any(r["severity"] in ("critical", "high") for r in results)
    return 1 if has_serious else 0


if __name__ == "__main__":
    sys.exit(main())

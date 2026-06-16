#!/usr/bin/env python3
"""
tautology-audit.py — Detect tautological proofs counted as done (16th integrity dimension).

Finds theorems that typecheck and have no sorry, but prove nothing meaningful:

1. TAUTOLOGY: Proof restates hypotheses (conclusion ⊆ hypotheses)
   e.g., born_rule_from_algorithmic_probability: "if normalized then normalized"

2. DEFINITIONAL: `def x := val; theorem : x = val := rfl`
   e.g., weinbergAngle_GUT_value: just unfolds a definition

3. PLACEHOLDER_DEP: Proof only works because a structure field is `True`
   e.g., horizontalLift_exists: works only because is_horizontal : True

4. TRIVIAL_EXISTENCE: `∃ x, x = f y` proved by `⟨f y, rfl⟩`
   e.g., computable_physics_complete_bridge

These are counted as "done" in sorry-db but don't constitute genuine mathematical progress.

Usage:
  python3 scripts/tautology-audit.py               # full report
  python3 scripts/tautology-audit.py --summary      # counts only
  python3 scripts/tautology-audit.py --json         # machine-readable
"""

import json
import os
import re
import sys
import argparse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")

# Files the scanner could not read — surfaced in every output mode so an
# unreadable file is never indistinguishable from a clean one.
FILES_SKIPPED = []

# ============================================================
# Detection patterns
# ============================================================

# Pattern 1: definitional tautology — `def X := expr ... theorem : X = expr := rfl`
# We look for `theorem ... := rfl` or `theorem ... := by rfl`
RFL_PROOF_RE = re.compile(
    r"^\s*(theorem|lemma)\s+(\S+).*:=\s*rfl\s*$"
)

# Pattern 2: trivial existence — proof body is `⟨..., rfl⟩` or `exact ⟨..., rfl⟩`
TRIVIAL_EXIST_RE = re.compile(
    r"exact\s*⟨[^⟩]*,\s*rfl⟩"
)

# Pattern 3: proof uses `trivial` to close a goal that depends on True placeholder
# Look for theorems whose proof body ends with `, trivial⟩` indicating a True field
TRIVIAL_FIELD_RE = re.compile(
    r",\s*trivial⟩"
)

# Declaration header — canonical regex from _lean_decl_re (handles
# private/protected/noncomputable/… modifiers and same-line @[…] attributes;
# the old in-file copy missed ~840 private/protected/attributed decls).
DECL_RE = decl_re("theorem", "lemma")

# Stop condition for proof-body extraction: ANY declaration kind ends the
# previous proof body (so bodies don't bleed across skipped declarations).
STOP_RE = decl_re()


def extract_proof_body(lines, start_idx):
    """Extract the proof body of a declaration starting at start_idx.

    Returns (proof_text, end_line) — the text after `:= by` or `:=`.
    """
    proof_lines = []
    i = start_idx
    in_proof = False
    while i < min(start_idx + 60, len(lines)):
        line = lines[i]
        stripped = line.strip()

        if not in_proof:
            if ":= by" in stripped or stripped.endswith(":= by"):
                in_proof = True
                # Capture remainder after := by
                after = stripped.split(":= by", 1)[1].strip()
                if after:
                    proof_lines.append(after)
            elif ":= rfl" in stripped:
                return "rfl", i
            elif ":=" in stripped and not stripped.endswith(":="):
                in_proof = True
                after = stripped.split(":=", 1)[1].strip()
                if after:
                    proof_lines.append(after)
            elif stripped.endswith(":="):
                in_proof = True
        else:
            # Stop at next top-level declaration or empty section marker
            if STOP_RE.match(stripped) or stripped.startswith("/-!"):
                break
            if stripped.startswith("section ") or stripped.startswith("end "):
                break
            proof_lines.append(stripped)
        i += 1

    return "\n".join(proof_lines), i


def extract_signature(lines, start_idx):
    """Extract the type signature (hypotheses + conclusion) of a declaration."""
    sig_lines = []
    i = start_idx
    while i < min(start_idx + 25, len(lines)):
        line = lines[i]
        sig_lines.append(line)
        if ":= by" in line or ":= rfl" in line or line.strip().endswith(":="):
            break
        if line.strip() == "sorry":
            break
        i += 1
    return "\n".join(sig_lines)


def is_tautological_signature(sig_text):
    """Check if the conclusion merely restates the hypothesis.

    Pattern: ∀ ... (h : P) ... : P  — conclusion is just a hypothesis.
    """
    # Clean up
    clean = re.sub(r"--.*$", "", sig_text, flags=re.MULTILINE)
    clean = re.sub(r"\s+", " ", clean).strip()

    # Extract hypotheses and conclusion
    # Look for the pattern: (h : X) → ... : ... X ...
    # Simple heuristic: find last `:` before `:=`, that's the conclusion
    before_assign = clean.split(":=")[0] if ":=" in clean else clean
    parts = before_assign.rsplit(":", 1)
    if len(parts) < 2:
        return False, ""

    conclusion = parts[1].strip()

    # Find all hypothesis types
    hyps = re.findall(r"\((?:\w+\s*:\s*)([^)]+)\)", before_assign)

    # Check if conclusion is essentially identical to a hypothesis
    norm_conclusion = re.sub(r"\s+", "", conclusion).lower()
    for hyp in hyps:
        norm_hyp = re.sub(r"\s+", "", hyp).lower()
        # Exact match or conclusion is a conjunction of hypothesis terms
        if norm_hyp == norm_conclusion:
            return True, f"conclusion '{conclusion.strip()[:60]}' restates hypothesis"
        # Check if conclusion is (A ∧ B) where both A and B appear in hypotheses
        if "∧" in norm_conclusion:
            conjuncts = [c.strip() for c in conclusion.split("∧")]
            hyp_norms = [re.sub(r"\s+", "", h).lower() for h in hyps]
            if all(any(re.sub(r"\s+", "", c).lower() in hn for hn in hyp_norms)
                   for c in conjuncts):
                return True, f"conclusion conjuncts all appear in hypotheses"

    return False, ""


def _strip_block_comments(src: str) -> str:
    """Replace `/- ... -/` block comments (nested-aware) with same-shape
    whitespace so line numbers and columns stay stable. Prevents
    DECL_RE from matching prose like "this theorem a trivial unfolding"
    inside docstrings (phantom-declaration bug observed in session 241)."""
    out = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        if depth == 0 and i + 1 < n and src[i] == '/' and src[i+1] == '-':
            depth = 1
            out.append('  ')
            i += 2
            continue
        if depth > 0:
            if i + 1 < n and src[i] == '/' and src[i+1] == '-':
                depth += 1
                out.append('  ')
                i += 2
                continue
            if i + 1 < n and src[i] == '-' and src[i+1] == '/':
                depth -= 1
                out.append('  ')
                i += 2
                continue
            out.append('\n' if src[i] == '\n' else ' ')
            i += 1
            continue
        out.append(src[i])
        i += 1
    return ''.join(out)


def scan_file(filepath):
    """Scan a single Lean file for tautological proofs.

    Returns list of {file, line, decl_name, pattern, detail, severity}.
    """
    results = []
    try:
        # errors="replace" so a stray non-UTF8 byte cannot drop a whole file
        # from the fraud scan; OSError (permissions etc.) is warned, not
        # silently swallowed.
        with open(filepath, "r", encoding="utf-8", errors="replace") as f:
            content = f.read()
    except OSError as e:
        rel = os.path.relpath(filepath, PROJECT_DIR)
        FILES_SKIPPED.append(rel)
        print(f"WARNING: skipped unreadable file {rel}: {e}", file=sys.stderr)
        return results

    # Strip block comments so prose in docstrings isn't parsed as
    # declarations. Preserves line numbers via same-shape whitespace.
    content = _strip_block_comments(content)

    lines = content.split("\n")
    rel_path = os.path.relpath(filepath, PROJECT_DIR)

    for i, line in enumerate(lines):
        dm = DECL_RE.match(line)
        if not dm:
            continue

        kind = dm.group("kind")
        name = dm.group("name")

        # Only check theorems/lemmas
        if kind not in ("theorem", "lemma"):
            continue

        sig_text = extract_signature(lines, i)
        proof_body, _ = extract_proof_body(lines, i)

        # Skip if has sorry (it's honestly incomplete)
        if "sorry" in proof_body:
            continue

        # Pattern 1: definitional rfl
        if proof_body.strip() == "rfl":
            # Check that it's proving X = literal where X is just defined as that literal
            results.append({
                "file": rel_path,
                "line": i + 1,
                "decl_name": name,
                "pattern": "definitional_rfl",
                "detail": f"proved by rfl (unfolds definition to itself)",
                "severity": "medium",
            })
            continue

        # Pattern 2: tautological signature (conclusion restates hypothesis)
        is_taut, taut_detail = is_tautological_signature(sig_text)
        if is_taut:
            results.append({
                "file": rel_path,
                "line": i + 1,
                "decl_name": name,
                "pattern": "tautology",
                "detail": taut_detail,
                "severity": "high",
            })
            continue

        # Pattern 3: trivial existence (⟨x, rfl⟩)
        if TRIVIAL_EXIST_RE.search(proof_body):
            # Check if the conclusion is ∃ x, x = f(...)
            clean_sig = re.sub(r"\s+", " ", sig_text)
            if re.search(r"∃\s*\(\w+\s*:\s*\w+\)\s*,\s*\w+\s*=", clean_sig):
                results.append({
                    "file": rel_path,
                    "line": i + 1,
                    "decl_name": name,
                    "pattern": "trivial_existence",
                    "detail": "∃ x, x = f(...) proved by ⟨f(...), rfl⟩",
                    "severity": "medium",
                })
                continue

        # Pattern 4: proof closes a True placeholder field with `trivial`
        if TRIVIAL_FIELD_RE.search(proof_body):
            # Check if there's a comment about is_horizontal or placeholder
            context = "\n".join(lines[max(0,i-3):min(len(lines),i+20)])
            if "placeholder" in context.lower() or "is_horizontal" in context.lower():
                results.append({
                    "file": rel_path,
                    "line": i + 1,
                    "decl_name": name,
                    "pattern": "placeholder_dep",
                    "detail": "proof closes True placeholder field with trivial",
                    "severity": "high",
                })

    return results


def scan_all(scan_root=None):
    """Scan all Lean files under scan_root (default: the PhysProof/ tree).

    scan_root lets the honesty self-test point the detector at the planted-fraud
    corpus (tests/honesty-fraud-corpus/) instead of the live tree. (audit
    2026-06-16, #6)"""
    all_results = []
    for root, _dirs, files in os.walk(scan_root or LEAN_DIR):
        for fname in sorted(files):
            if not fname.endswith(".lean"):
                continue
            fpath = os.path.join(root, fname)
            all_results.extend(scan_file(fpath))
    return all_results


def check_sorry_db_status(results):
    """Cross-reference findings with sorry-db to find false-done entries.

    A `done` entry that matches a tautology pattern is a false-done UNLESS
    the project has already honestly self-classified it as vacuous (via the
    classifier's `proof_kind=vacuous` or the `vacuous=true` field). The
    honest demotion already adjusts the genuine count downward; surfacing
    it again as "false-done" is double-counting (session 331 calibration)."""
    if not os.path.isfile(SORRY_DB_PATH):
        return []

    with open(SORRY_DB_PATH) as f:
        db = json.load(f)

    false_done = []
    tracked_tautologies = []
    finding_names = {r["decl_name"] for r in results}

    for entry in db.get("sorrys", []):
        if entry.get("status") != "done":
            continue
        # Match by name (strip "theorem " prefix if present)
        entry_name = entry.get("name", "")
        clean_name = re.sub(r"^(theorem|lemma|def)\s+", "", entry_name)
        if clean_name not in finding_names:
            continue
        record = {
            "name": clean_name,
            "file": entry.get("file", ""),
            "line": entry.get("line", 0),
        }
        # Honest tracking: the project has self-classified this as vacuous
        # (via classifier `proof_kind=vacuous` or the explicit `vacuous` flag).
        # That demotion already reduces the genuine count, so it's not "false-done".
        if entry.get("vacuous") or entry.get("proof_kind") == "vacuous":
            tracked_tautologies.append(record)
            continue
        false_done.append(record)

    # Stash tracked count on the function for callers that want it.
    check_sorry_db_status.last_tracked = tracked_tautologies
    return false_done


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
        print("No tautological proofs found.")
        return

    by_severity = {}
    for r in results:
        sev = r["severity"]
        if sev not in by_severity:
            by_severity[sev] = []
        by_severity[sev].append(r)

    false_done = check_sorry_db_status(results)

    print(f"\n{'='*70}")
    print(f"  TAUTOLOGY AUDIT — {len(results)} tautological proofs")
    print(f"{'='*70}\n")

    for severity in ["critical", "high", "medium", "low"]:
        group = by_severity.get(severity, [])
        if not group:
            continue
        color = SEVERITY_COLORS.get(severity, "")
        desc = {
            "critical": "Proof is vacuous despite no sorry",
            "high": "Proof restates hypothesis or depends on True placeholder",
            "medium": "Definitional rfl or trivial existence",
            "low": "Minor tautology",
        }[severity]
        print(f"  {color}[{severity.upper()}]{RESET} {desc}")
        print(f"  {'-'*60}")
        for r in sorted(group, key=lambda x: (x["file"], x["line"])):
            print(f"  {color}{severity.upper():8s}{RESET} "
                  f"{r['file']}:{r['line']}  "
                  f"{r['decl_name']}  "
                  f"({r['pattern']}: {r['detail'][:60]})")
        print()

    if false_done:
        print(f"  \033[1;33mFALSE-DONE: {len(false_done)} tautological proofs are "
              f"marked 'done' in .sorry-db:\033[0m")
        for fd in false_done:
            print(f"    {fd['name']} ({fd['file']}:{fd['line']})")
        print()

    tracked = getattr(check_sorry_db_status, "last_tracked", []) or []
    if tracked:
        print(f"  \033[36mTRACKED-VACUOUS: {len(tracked)} tautological proofs are "
              f"honestly demoted (proof_kind=vacuous):\033[0m")
        for tr in tracked:
            print(f"    {tr['name']} ({tr['file']}:{tr['line']})")
        print()

    by_pattern = {}
    for r in results:
        p = r["pattern"]
        by_pattern[p] = by_pattern.get(p, 0) + 1

    print(f"{'='*70}")
    counts = {s: len(g) for s, g in by_severity.items()}
    print(f"  Summary: "
          f"{counts.get('critical', 0)} critical, "
          f"{counts.get('high', 0)} high, "
          f"{counts.get('medium', 0)} medium, "
          f"{counts.get('low', 0)} low")
    for p in sorted(by_pattern, key=lambda x: -by_pattern[x]):
        print(f"    {p}: {by_pattern[p]}")
    if false_done:
        print(f"  False-done in sorry-db: {len(false_done)}")
    if tracked:
        print(f"  Tracked-vacuous in sorry-db: {len(tracked)}")
    if FILES_SKIPPED:
        print(f"  WARNING: {len(FILES_SKIPPED)} unreadable files skipped "
              f"(unscanned territory)")
    print(f"{'='*70}\n")


def print_summary(results):
    by_severity = {}
    for r in results:
        sev = r["severity"]
        by_severity[sev] = by_severity.get(sev, 0) + 1

    false_done = check_sorry_db_status(results)

    parts = []
    for sev in ["critical", "high", "medium", "low"]:
        if sev in by_severity:
            parts.append(f"{by_severity[sev]} {sev}")

    print(f"Tautologies: {len(results)} "
          f"({', '.join(parts)})"
          + (f", {len(false_done)} false-done" if false_done else "")
          + (f", {len(FILES_SKIPPED)} files skipped" if FILES_SKIPPED else ""))


def print_json(results):
    false_done = check_sorry_db_status(results)
    tracked = getattr(check_sorry_db_status, "last_tracked", []) or []
    output = {
        "total": len(results),
        "by_severity": {},
        "by_pattern": {},
        "false_done": false_done,
        "tracked_vacuous": tracked,
        "files_skipped": FILES_SKIPPED,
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
        description="Detect tautological proofs counted as done (16th integrity dimension)"
    )
    parser.add_argument("--json", action="store_true", help="Machine-readable JSON output")
    parser.add_argument("--summary", action="store_true", help="Print counts only")
    parser.add_argument("--file", type=str, default=None, help="Scan a single file")
    parser.add_argument("--root", type=str, default=None,
                        help="Scan this directory instead of PhysProof/ (honesty self-test corpus)")
    args = parser.parse_args()

    if args.file:
        fpath = args.file
        if not os.path.isabs(fpath):
            fpath = os.path.join(PROJECT_DIR, fpath)
        results = scan_file(fpath)
    else:
        scan_root = args.root
        if scan_root and not os.path.isabs(scan_root):
            scan_root = os.path.join(PROJECT_DIR, scan_root)
        results = scan_all(scan_root)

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

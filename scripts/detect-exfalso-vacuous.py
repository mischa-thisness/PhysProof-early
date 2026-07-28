#!/usr/bin/env python3
"""
detect-exfalso-vacuous.py — Detect theorems whose proof derives the
conclusion from `exfalso` on an impossible hypothesis.

The `bit_implies_it` pattern (PhysProof/Targets/ItFromBitBridge.lean:347):

    theorem bit_implies_it ... := by
      exfalso
      obtain ⟨Δ, ...⟩ := hgap [0] ...
      ...
      linarith

If `hgap` can only hold on non-empty spectra but we feed it `[0]` (a
singleton ground state), the hypothesis is False → anything follows.
The theorem typechecks, `#print axioms` is clean, but nothing was proved.

Detection strategy
------------------
1. Scan theorem proofs for an `exfalso` tactic early in the proof body
   (first non-trivial line).
2. If the proof then extracts a contradiction by pattern-matching on a
   hypothesis, flag the theorem as potentially exfalso-vacuous.
3. Secondary signal: comments or docstrings admitting the pattern
   (phrases like "proof is by exfalso", "structural mismatch",
   "contradiction from hypothesis").

This produces false positives for legitimate contradiction proofs
(e.g., classical negation, case analysis) but every finding warrants
a human review — that is the point.

Output: `.exfalso-vacuous-report.json`

Usage:
    python3 scripts/detect-exfalso-vacuous.py
    python3 scripts/detect-exfalso-vacuous.py --summary
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".exfalso-vacuous-report.json")

# Proof-bearing declaration headers — canonical regex from _lean_decl_re
# (covers private/protected/… modifiers and same-line @[…] attributes).
THEOREM_DECL_RE = decl_re("theorem", "lemma")

# Phrases in comments that self-indict an exfalso-vacuous proof.
SELF_INDICT_PATTERNS = [
    r"\bexfalso\b.*\bcontradict", r"\bproof\s+is\s+by\s+exfalso\b",
    r"structural\s+mismatch", r"vacuously\s+true", r"hypothesis\s+is\s+false",
    r"contradiction\s+from\s+hypothesis", r"can\s+never\s+hold",
    r"requires\s+both.*contradiction",
]


def find_lean_files(root):
    out = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                out.append(os.path.join(dirpath, f))
    return sorted(out)


def extract_theorems_with_context(filepath):
    """Yield {name, line, proof_raw, proof_clean, preceding_comment}."""
    try:
        with open(filepath, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        return
    lines = content.split("\n")

    i = 0
    while i < len(lines):
        m = THEOREM_DECL_RE.match(lines[i])
        if not m:
            i += 1
            continue
        name = m.group("name")
        thm_line = i + 1
        # Capture preceding docstring / comments
        preceding = []
        k = i - 1
        while k >= 0 and k > i - 30:
            ls = lines[k].strip()
            if ls.startswith("--") or ls.startswith("/-") or ls.endswith("-/") or ls.startswith("*") or ls == "":
                preceding.append(lines[k])
                k -= 1
            else:
                break
        preceding_text = "\n".join(reversed(preceding))

        # Capture proof body (same logic as other scanners)
        sig_parts = [lines[i]]
        j = i + 1
        combined = lines[i]
        while ":=" not in combined and j < len(lines) and j < i + 200:
            sig_parts.append(lines[j])
            combined = "\n".join(sig_parts)
            j += 1
        if ":=" not in combined:
            i = j
            continue
        _, _, body_start = combined.partition(":=")
        body_parts = [body_start]
        k2 = j
        while k2 < len(lines) and k2 < j + 500:
            stripped = lines[k2].strip()
            if re.match(
                DECL_PREFIX +
                r"(theorem|lemma|def|noncomputable|instance|class|structure|namespace|end\s|open\\s(?![^\\n]*\\bin\\b)|assert_no_sorry|#check|#eval|#print|axiom\b)",
                stripped,
            ):
                break
            body_parts.append(lines[k2])
            k2 += 1
        proof_raw = "\n".join(body_parts)
        # Proof without comments for tactic detection
        proof_clean_lines = []
        for ln in proof_raw.split("\n"):
            stripped_ln = re.sub(r"--.*$", "", ln).rstrip()
            if stripped_ln:
                proof_clean_lines.append(stripped_ln)
        proof_clean = "\n".join(proof_clean_lines)
        yield {
            "name": name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_line,
            "proof_raw": proof_raw.strip(),
            "proof_clean": proof_clean.strip(),
            "preceding_comment": preceding_text,
        }
        i = k2 if k2 > i else i + 1


def is_exfalso_proof(proof_clean):
    """True if `exfalso` appears as one of the first tactic calls.

    Looks at the first 4 non-empty lines inside a `by` block.
    """
    p = proof_clean.strip()
    if not p.startswith("by"):
        return False
    inner = p[2:].lstrip(" \n")
    lines = [ln.strip() for ln in inner.split("\n") if ln.strip()]
    for ln in lines[:4]:
        if re.match(r"exfalso\b|absurd\b", ln):
            return True
    return False


def has_self_indict(text):
    t = text.lower()
    for pat in SELF_INDICT_PATTERNS:
        if re.search(pat, t, flags=re.IGNORECASE):
            return True
    return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when high-severity (self-indicted) "
                         "exfalso-vacuous findings exist (CI/gate mode; "
                         "fails closed with exit 2 when nothing was scanned)")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report file; use for adversarial "
                         "self-test against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    skip_report_write = args.root is not None
    lean_files = find_lean_files(scan_root)
    findings = []
    for fp in lean_files:
        for thm in extract_theorems_with_context(fp):
            proof = thm["proof_clean"]
            if is_exfalso_proof(proof):
                severity = "high" if has_self_indict(thm["proof_raw"] + "\n" + thm["preceding_comment"]) else "low"
                findings.append({
                    "name": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "severity": severity,
                    "self_indicted": severity == "high",
                    "proof_preview": thm["proof_raw"][:200].replace("\n", " | "),
                })

    # Self-indicted findings first
    findings.sort(key=lambda f: (0 if f["self_indicted"] else 1, f["name"]))

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "total_findings": len(findings),
        "high_severity": sum(1 for f in findings if f["severity"] == "high"),
        "findings": findings,
    }
    if not skip_report_write:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    # Gate mode: nonzero exit on high-severity findings; fail CLOSED when
    # the scan saw nothing (a missing/unreadable tree must not pass a gate).
    gate_exit = 0
    if args.gate:
        if not lean_files:
            print("GATE FAIL (closed): no Lean files scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif report["high_severity"] > 0:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        print(f"Exfalso-vacuous findings: {len(findings)} (high severity: {report['high_severity']})")
        return gate_exit

    print("=" * 70)
    print(f"EXFALSO-VACUOUS SCANNER — {len(findings)} theorems (high: {report['high_severity']})")
    print("=" * 70)
    print()
    print("HIGH SEVERITY (self-indicted — comment admits the vacuity)")
    print("-" * 70)
    for f in findings:
        if f["severity"] == "high":
            print(f"  {f['file']}:{f['line']}  {f['name']}")
            print(f"    {f['proof_preview'][:140]}")
    print()
    print("LOW SEVERITY (exfalso proof — may be legitimate contradiction)")
    print("-" * 70)
    low_count = 0
    for f in findings:
        if f["severity"] == "low":
            low_count += 1
            if low_count > 20:
                continue
            print(f"  {f['file']}:{f['line']}  {f['name']}")
    if low_count > 20:
        print(f"  ... and {low_count - 20} more")
    print()
    print("=" * 70)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())

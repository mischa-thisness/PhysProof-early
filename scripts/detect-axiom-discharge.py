#!/usr/bin/env python3
"""
detect-axiom-discharge.py — Detect theorems whose proof is essentially a
single application of a named axiom.

A theorem like

    theorem simply_connected (n : Nat) (hn : 2 <= n) : SimplyConnectedSpace _ :=
      su_n_simply_connected_axiom n hn

is counted as "proved" in .sorry-db, but the proof is just invoking an axiom
that literally states the conclusion. This is one step removed from a `sorry`
with an AUDIT comment — the axiom IS the debt.

We call this "axiom-discharged": the Lean kernel accepts it, but the semantic
content is "assume some_axiom; QED".

Detection strategy
------------------
1. Enumerate all axiom declarations in the project (both public and private).
2. For each theorem, extract the proof body.
3. If the proof's *first token* (first identifier-like word) is the name of
   a project axiom, tag the theorem as "axiom-discharged" and record the
   axiom name.
4. Also flag the `exact <axiom>` / `apply <axiom>` / `by exact <axiom>`
   patterns.
5. Skip Mathlib axioms — we only care about PhysProof's own axioms.

Output: `.axiom-discharge-report.json`

Usage:
    python3 scripts/detect-axiom-discharge.py
    python3 scripts/detect-axiom-discharge.py --summary
    python3 scripts/detect-axiom-discharge.py --json
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import AXIOM_LINE_RE, DECL_PREFIX, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")

IDENT_RE = re.compile(r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿']*")

# Proof-bearing declaration headers — canonical regex from _lean_decl_re
# (covers `private theorem` wrappers like SpectralTheorem.lean's
# tendsto_product_tfc, which the old in-file copy skipped).
THEOREM_DECL_RE = decl_re("theorem", "lemma")


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def strip_comments(s):
    """Strip block (/- -/) and line (--) comments."""
    out = []
    depth = 0
    i = 0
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
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    s = "".join(out)
    return re.sub(r"--.*$", "", s, flags=re.MULTILINE)


def collect_axioms(files, clean_cache=None):
    """Return dict: axiom_name → [file:line, ...]"""
    axioms = {}
    for fp in files:
        if clean_cache is not None and fp in clean_cache:
            clean = clean_cache[fp]
        else:
            try:
                with open(fp, "r", encoding="utf-8") as fh:
                    content = fh.read()
            except (OSError, UnicodeDecodeError):
                continue
            clean = strip_comments(content)
            if clean_cache is not None:
                clean_cache[fp] = clean
        for i, line in enumerate(clean.split("\n"), 1):
            m = AXIOM_LINE_RE.match(line)
            if m:
                name = m.group("name")
                axioms.setdefault(name, []).append(
                    f"{os.path.relpath(fp, PROJECT_DIR)}:{i}"
                )
    return axioms


def extract_theorem_proofs(filepath, clean=None):
    """Yield {name, line, proof_text} for each theorem."""
    if clean is None:
        try:
            with open(filepath, "r", encoding="utf-8") as fh:
                content = fh.read()
        except (OSError, UnicodeDecodeError):
            return
        clean = strip_comments(content)
    lines = clean.split("\n")

    i = 0
    while i < len(lines):
        m = THEOREM_DECL_RE.match(lines[i])
        if not m:
            i += 1
            continue
        name = m.group("name")
        thm_line = i + 1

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
        k = j
        while k < len(lines) and k < j + 300:
            stripped = lines[k].strip()
            if re.match(
                DECL_PREFIX +
                r"(theorem|lemma|def|noncomputable|instance|class|structure|namespace|end\s|open\s(?![^\n]*\bin\b)|assert_no_sorry|#check|#eval|#print|axiom\b)",
                stripped,
            ):
                break
            body_parts.append(lines[k])
            k += 1
        proof_text = "\n".join(body_parts).strip()
        yield {
            "name": name,
            "file": os.path.relpath(filepath, PROJECT_DIR),
            "line": thm_line,
            "proof_text": proof_text,
        }
        i = k if k > i else i + 1


def classify_discharge(proof, axiom_names):
    """Return axiom_name if the proof is an axiom discharge; else None.

    Patterns (all yield the axiom invoked):
      - `axiom_name arg1 arg2 ...`           (direct term-mode)
      - `by exact axiom_name ...`             (tactic-mode exact)
      - `by apply axiom_name ...`             (tactic-mode apply)
      - `by\n  exact axiom_name ...`          (multi-line tactic)
      - `@axiom_name ... ...`                 (explicit-mode)
    """
    p = proof.strip()
    if not p:
        return None

    # Try direct term-mode: first token is an identifier
    first_tokens = p.split(None, 3)
    if not first_tokens:
        return None
    first = first_tokens[0].lstrip("@")
    if first in axiom_names:
        return first

    # Term-mode PROJECTION/ELIM discharge (audit 2026-06-16, #11): `AXIOM.mp h`,
    # `AXIOM.1`, `AXIOM.symm`, `AXIOM.choose` — the projection adds no content,
    # the axiom IS the proof. Only a FIXED set of known projection suffixes is
    # stripped, so a genuinely namespaced axiom `Ns.foo_axiom` (whose name simply
    # contains a dot) is NOT mis-split into a phantom projection.
    proj = re.match(
        r"@?(.+?)((?:\.(?:mp|mpr|symm|left|right|elim|out|val|"
        r"choose|choose_spec|property|1|2))+)$",
        first_tokens[0])
    if proj and proj.group(1).lstrip("@") in axiom_names:
        return proj.group(1).lstrip("@")

    # Eta-wrapper discharge (audit 2026-06-16, #11): `fun x => AXIOM ...` — the
    # lambda adds no content; the post-arrow head is the axiom. Conservative:
    # the `[^=]*` binder scan stops at the first `=`, so a lambda binding an
    # equality hypothesis is simply not matched (a miss, never a false flag).
    eta = re.match(r"fun\b[^=]*=>\s*@?(\S+)", p)
    if eta and eta.group(1).lstrip("@") in axiom_names:
        return eta.group(1).lstrip("@")

    # Match `by exact NAME ...` or `by apply NAME ...` (single line)
    m = re.match(r"by\s+(exact|apply)\s+@?(\S+)", p)
    if m and m.group(2) in axiom_names:
        return m.group(2)

    # Multi-line `by` block: look at the first tactic line
    if p.startswith("by"):
        inner = p[2:].lstrip("\n ").lstrip()
        m = re.match(r"(exact|apply)\s+@?(\S+)", inner)
        if m and m.group(2) in axiom_names:
            return m.group(2)
        # `by  <newline>  exact NAME`
        for ln in inner.split("\n"):
            ls = ln.strip()
            if not ls:
                continue
            m = re.match(r"(exact|apply|refine)\s+@?(\S+)", ls)
            if m and m.group(2) in axiom_names:
                return m.group(2)
            break  # only look at the first non-empty tactic line

    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when axiom-discharged theorems exist "
                         "(CI/gate mode; fails closed with exit 2 when "
                         "nothing was scanned)")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report file; use for adversarial "
                         "self-test against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    skip_report_write = args.root is not None
    files = find_lean_files(scan_root)
    clean_cache = {}
    axioms = collect_axioms(files, clean_cache=clean_cache)
    axiom_names = set(axioms.keys())
    # Also allow `Namespace.axiom_name` references to resolve to `axiom_name`
    short_to_full = {}
    for full in axiom_names:
        if "." in full:
            short_to_full.setdefault(full.split(".")[-1], []).append(full)

    findings = []
    for fp in files:
        for thm in extract_theorem_proofs(fp, clean=clean_cache.get(fp)):
            axiom = classify_discharge(thm["proof_text"], axiom_names)
            # Also try short names (e.g., proof says `foo_axiom` but axiom is `Ns.foo_axiom`)
            if not axiom:
                first = thm["proof_text"].split(None, 1)[0].lstrip("@") if thm["proof_text"].strip() else ""
                if first in short_to_full and len(short_to_full[first]) == 1:
                    axiom = short_to_full[first][0]
            if axiom:
                findings.append({
                    "theorem": thm["name"],
                    "file": thm["file"],
                    "line": thm["line"],
                    "axiom": axiom,
                    "axiom_location": axioms.get(axiom, [None])[0],
                    "proof_preview": thm["proof_text"][:140].replace("\n", " "),
                })

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "total_axioms": len(axiom_names),
        "total_findings": len(findings),
        "findings": findings,
    }
    if not skip_report_write:
        from _atomic_json import write_json
        write_json(REPORT_PATH, report)

    # Gate mode: nonzero exit on findings; fail CLOSED when the scan saw
    # nothing (a missing/unreadable tree must not pass a gate).
    gate_exit = 0
    if args.gate:
        if not files:
            print("GATE FAIL (closed): no Lean files scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif findings:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        print(f"Axiom-discharged theorems: {len(findings)} / axioms in project: {len(axiom_names)}")
        return gate_exit

    print("=" * 70)
    print(f"AXIOM-DISCHARGE SCANNER — {len(findings)} theorems flagged")
    print(f"  Project axioms: {len(axiom_names)}")
    print("=" * 70)
    print()
    for f in findings[:80]:
        print(f"  {f['file']}:{f['line']}  {f['theorem']}")
        print(f"    discharges → {f['axiom']}   (axiom at {f['axiom_location']})")
    if len(findings) > 80:
        print(f"  ... and {len(findings) - 80} more (see {os.path.relpath(REPORT_PATH, PROJECT_DIR)})")
    print()
    print("=" * 70)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())

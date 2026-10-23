#!/usr/bin/env python3
"""
detect-totalised-operator-axiom.py — the PRE-ATTEMPT AXIOM GATE.

The blindest spot in the repo's honesty machinery is an `axiom` declaration:
it has no body for the conditional-form / axiom-discharge / exfalso / vacuous
detectors to read, it is not an open `sorry` for triage, and the kernel
asserts it true. The existing detectors all inspect theorem/structure
*bodies*; none inspects an axiom's *conclusion*.

This script targets ONE empirically-confirmed false-axiom class:

    a universally-quantified IDENTITY (an `=` / `≠` / `=ᵐ` conclusion) over an
    operator that has been TOTALISED by extension-by-zero on a `Memℓp` /
    `dite` guard — i.e. an unbounded operator made total by `if h : Memℓp …
    then ⟨…, h⟩ else 0`.

Why this class is dangerous (sessions 650/651/653/654):
  - `creation_adjoint_axiom` (s650): FALSE — a universal adjoint identity over
    the `dite`-totalised creation operator. The operator is UNBOUNDED, so the
    identity fails off the finite-particle domain (the `else 0` branch breaks
    it). Replaced by a domain-restricted theorem `creationH_adjoint`.
  - `ccr_axiom` (s651): FALSE for the same structural reason (bosonic, √(n+1)
    growth ⇒ unbounded). Discharged to the domain-restricted theorem `ccr`.
  - `car_axiom` (s654): SOUND but only because the FERMIONIC operator is
    Pauli-bounded by ‖f‖ — so the identity holds on ALL of `lp²`. Discharged
    to the theorem `car`.

The discriminator, in one line: **bounded ⇒ likely sound; unbounded ⇒
suspect, counterexample-probe it.** Two false axioms in three sessions argue
for automating the catch BEFORE the next one is asserted (carry-forward #2,
recurring ×4 across s650–s654).

Detection
---------
1. Enumerate every `axiom` / `private axiom` declaration (canonical
   `_lean_decl_re.AXIOM_LINE_RE`; covers `private axiom`, which the bare
   `^axiom` regex missed — s647).
2. Build the set of TOTALISED operators: every `def` whose body carries the
   extension-by-zero signature (a `Memℓp`/`dite` guard AND an `else 0`
   branch). Unioned with a small curated seed (`creation`, `annihilation`)
   so a renamed wrapper is still covered.
3. Flag an axiom iff its statement (a) contains a top-level equation token
   (` = ` / ` ≠ ` / `=ᵐ`, in Lean's spaced-infix convention) AND
   (b) references ≥1 totalised-operator name.
4. Severity:
     SUSPECT — no sibling boundedness lemma (`*_bounded` / `*_norm_le` /
               `*_opNorm*`) for the referenced operator ⇒ likely unbounded ⇒
               COUNTEREXAMPLE-PROBE before trusting (the CCR / creation-adjoint
               failure mode).
     REVIEW  — a boundedness sibling exists ⇒ likely sound (the fermionic CAR
               case) ⇒ a human/Claude should still confirm domain coverage.

This is a PRE-ATTEMPT gate, not a proof checker: a flag PROMPTS the boundedness
probe (`scripts/axle.py disprove …` or a hand counterexample), it does not by
itself condemn the axiom. Conservative by design — it may flag an axiom whose
`=` sits in a hypothesis rather than the conclusion; that costs one probe, and
the negative controls (combinatorial axioms over `Sym` / `⋀` that name no
totalised operator) are never flagged.

A CLEAN live run is itself a result: it confirms the false-axiom class is
cleared on the current tree (true since s654) and that the gate stands guard
against reintroduction.

Output: `.totalised-operator-axiom-report.json`

Usage:
    python3 scripts/detect-totalised-operator-axiom.py
    python3 scripts/detect-totalised-operator-axiom.py --summary
    python3 scripts/detect-totalised-operator-axiom.py --json
    python3 scripts/detect-totalised-operator-axiom.py --gate    # exit 1 on SUSPECT
    python3 scripts/detect-totalised-operator-axiom.py --root tests/honesty-fraud-corpus
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import AXIOM_LINE_RE, DECL_RE, decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".totalised-operator-axiom-report.json")

# Curated seed of known extension-by-zero-on-Memℓp operators (FockSpace.lean
# `creation` / `annihilation`, lines ~4417/4439). In-scan discovery (below)
# is the primary mechanism; this seed is a backstop for renamed wrappers.
# Extend when a new totalised operator lands (number operator, smeared field).
SUSPECT_OPERATOR_SEED = {"creation", "annihilation"}

DEF_RE = decl_re("def")          # `def` / `noncomputable def` (modifier-tolerant)
THEOREM_RE = decl_re("theorem", "lemma")

# Totalisation signature inside a def body: a `Memℓp` / `dite`-guard plus an
# `else 0` branch.
MEMLP_GUARD_RE = re.compile(r"Mem(?:ℓp|Lp)|dite\b")
ELSE_ZERO_RE = re.compile(r"else\s+\(?\s*0\b")

# A propositional identity in Lean's spaced-infix convention: ` = `, ` ≠ `,
# or a.e.-equality `=ᵐ`. The spacing requirement excludes `:=`, `=>`, `==`,
# and the relation glyphs `≤` / `≥` (distinct codepoints).
EQUATION_RE = re.compile(r"\s=\s|\s≠\s|=ᵐ|\s=ᵐ")

# Boundedness-sibling tokens: their presence in a lemma name (alongside the
# operator name) downgrades SUSPECT → REVIEW.
BOUNDED_TOKEN_RE = re.compile(r"bounded|norm_le|opNorm|_bound\b|isBounded")

# Operator-name reference: a Lean identifier (unicode/primes/dots).
IDENT_RE = re.compile(r"[A-Za-z_Ͱ-Ͽἀ-῿][\w.Ͱ-Ͽἀ-῿']*")


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


_READ_CACHE = {}
_CLEAN_CACHE = {}


def strip_comments(s):
    """Strip block (/- -/, nestable) and line (--) comments, preserving
    line structure (so line numbers stay exact)."""
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if depth == 0 and s[i:i + 2] == "/-":
            depth = 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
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


def _read(fp):
    if fp in _READ_CACHE:
        return _READ_CACHE[fp]
    try:
        with open(fp, "r", encoding="utf-8") as fh:
            content = fh.read()
    except (OSError, UnicodeDecodeError):
        content = None
    _READ_CACHE[fp] = content
    return content


def _read_clean(fp):
    if fp in _CLEAN_CACHE:
        return _CLEAN_CACHE[fp]
    content = _read(fp)
    clean = strip_comments(content) if content is not None else None
    _CLEAN_CACHE[fp] = clean
    return clean


def collect_axioms(files):
    """Return list of {name, file, line, statement} for every axiom decl.

    `statement` is the full (possibly multi-line) declaration text from the
    axiom header up to — but not including — the next declaration header or a
    blank line, comment-stripped.
    """
    axioms = []
    for fp in files:
        clean = _read_clean(fp)
        if clean is None:
            continue
        lines = clean.split("\n")
        i = 0
        while i < len(lines):
            m = AXIOM_LINE_RE.match(lines[i])
            if not m:
                i += 1
                continue
            name = m.group("name")
            start = i
            parts = [lines[i]]
            j = i + 1
            # Accumulate continuation lines until the next decl header or a
            # blank line ends the statement.
            while j < len(lines) and j < i + 200:
                nxt = lines[j]
                if nxt.strip() == "":
                    break
                if DECL_RE.match(nxt) or re.match(
                    r"^\s*(namespace|end\b|open\b|section\b|#|assert_no_sorry)", nxt
                ):
                    break
                parts.append(nxt)
                j += 1
            axioms.append({
                "name": name,
                "file": os.path.relpath(fp, PROJECT_DIR),
                "line": start + 1,
                "statement": "\n".join(parts).strip(),
            })
            i = j if j > i else i + 1
    return axioms


def collect_totalised_operators(files):
    """Return the set of operator (def) names totalised by extension-by-zero.

    A def qualifies when its body carries BOTH a `Memℓp`/`dite` guard and an
    `else 0` branch.
    """
    ops = set(SUSPECT_OPERATOR_SEED)
    for fp in files:
        clean = _read_clean(fp)
        if clean is None:
            continue
        lines = clean.split("\n")
        i = 0
        while i < len(lines):
            m = DEF_RE.match(lines[i])
            if not m:
                i += 1
                continue
            name = m.group("name")
            # Capture the def body up to the next decl header / blank-ish gap.
            body = [lines[i]]
            j = i + 1
            while j < len(lines) and j < i + 120:
                nxt = lines[j]
                if DECL_RE.match(nxt) or re.match(
                    r"^\s*(namespace|end\b|open\b|section\b|#|assert_no_sorry)", nxt
                ):
                    break
                body.append(nxt)
                j += 1
            text = "\n".join(body)
            if MEMLP_GUARD_RE.search(text) and ELSE_ZERO_RE.search(text):
                # store both the bare name and its last dotted component
                ops.add(name)
                ops.add(name.split(".")[-1])
            i = j if j > i else i + 1
    return ops


def collect_lemma_names(files):
    names = set()
    for fp in files:
        clean = _read_clean(fp)
        if clean is None:
            continue
        for line in clean.split("\n"):
            m = THEOREM_RE.match(line)
            if m:
                names.add(m.group("name"))
    return names


def referenced_operators(statement, totalised_ops):
    """Operator names from `totalised_ops` that appear as identifiers in the
    axiom statement."""
    toks = set(IDENT_RE.findall(statement))
    # also catch dotted references resolving to a known short name
    short = {t.split(".")[-1] for t in toks}
    hits = []
    for op in totalised_ops:
        if op in toks or op in short:
            hits.append(op)
    return sorted(set(hits))


def severity_of(refs, lemma_names):
    """REVIEW if a boundedness sibling lemma exists for any referenced op
    (likely sound, the fermionic CAR case); else SUSPECT."""
    for op in refs:
        for ln in lemma_names:
            if op in ln and BOUNDED_TOKEN_RE.search(ln):
                return "REVIEW"
    return "SUSPECT"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 when a SUSPECT totalised-operator-identity "
                         "axiom exists (advisory pre-attempt gate; fails "
                         "closed with exit 2 when nothing was scanned)")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (skips writing the "
                         "production report; use for the adversarial self-test "
                         "against tests/honesty-fraud-corpus/)")
    args = ap.parse_args()

    scan_root = args.root if args.root else LEAN_DIR
    skip_report_write = args.root is not None
    files = find_lean_files(scan_root)

    totalised_ops = collect_totalised_operators(files)
    lemma_names = collect_lemma_names(files)
    axioms = collect_axioms(files)

    findings = []
    for ax in axioms:
        stmt = ax["statement"]
        if not EQUATION_RE.search(stmt):
            continue
        refs = referenced_operators(stmt, totalised_ops)
        if not refs:
            continue
        sev = severity_of(refs, lemma_names)
        findings.append({
            "axiom": ax["name"],
            "file": ax["file"],
            "line": ax["line"],
            "severity": sev,
            "totalised_operators": refs,
            "statement_preview": " ".join(stmt.split())[:200],
            "prompt": (
                "Is the referenced operator UNIFORMLY BOUNDED? If not, this "
                "universal identity over a `dite`-totalised (extended-by-zero) "
                "operator is suspect — counterexample-probe it "
                "(scripts/axle.py disprove, or a hand witness off the natural "
                "domain) BEFORE trusting. bounded ⇒ likely sound; "
                "unbounded ⇒ suspect (cf. ccr_axiom/creation_adjoint_axiom)."
            ),
        })

    n_suspect = sum(1 for f in findings if f["severity"] == "SUSPECT")
    n_review = sum(1 for f in findings if f["severity"] == "REVIEW")
    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "total_axioms": len(axioms),
        "totalised_operators": sorted(totalised_ops),
        "total_findings": len(findings),
        "suspect": n_suspect,
        "review": n_review,
        "findings": findings,
    }
    if not skip_report_write:
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        from _atomic_json import write_json
        write_json(REPORT_PATH, report, indent=2)

    gate_exit = 0
    if args.gate:
        if not files:
            print("GATE FAIL (closed): no Lean files scanned — missing or "
                  "unreadable source tree", file=sys.stderr)
            gate_exit = 2
        elif n_suspect:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        print(f"Totalised-operator-identity axioms: {len(findings)} "
              f"({n_suspect} SUSPECT, {n_review} REVIEW) / "
              f"{len(axioms)} axioms scanned")
        return gate_exit

    print("=" * 70)
    print("PRE-ATTEMPT AXIOM GATE — totalised-operator identity scan")
    print(f"  Axioms scanned:        {len(axioms)}")
    print(f"  Totalised operators:   {len(totalised_ops)} "
          f"({', '.join(sorted(totalised_ops)[:6])}"
          f"{' …' if len(totalised_ops) > 6 else ''})")
    print(f"  Flagged:               {len(findings)}  "
          f"({n_suspect} SUSPECT, {n_review} REVIEW)")
    print("=" * 70)
    if not findings:
        print("  ✓ no totalised-operator-identity axioms — class is clear "
              "(the gate stands guard against reintroduction).")
    for f in findings:
        print()
        print(f"  [{f['severity']}] {f['axiom']}   ({f['file']}:{f['line']})")
        print(f"    over: {', '.join(f['totalised_operators'])}")
        print(f"    {f['statement_preview']}")
        print(f"    → {f['prompt']}")
    print()
    print("=" * 70)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())

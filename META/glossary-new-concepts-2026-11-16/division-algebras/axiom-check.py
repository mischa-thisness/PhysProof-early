#!/usr/bin/env python3
"""List the axioms of every repository declaration the three review receipts cite.

Run from the worktree root, after author-entries.py:
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/axiom-check.py

Added in the repair round (2026-11-18), after an independent review found guard statements in the first
receipts that the sources did not support. The script

  1. reads reviews/*.json and collects every local source and every cited declaration from its
     lines_or_sections (structure fields and the module header are skipped);
  2. resolves each short name to its full name from the namespace blocks of the file at BASE;
  3. writes a scratch Lean file under .scratch-work/ (untracked, never committed) with one
     `#print axioms` per declaration, a theorem restating the one unnamed instance by inferInstance,
     and controls that must list the project axiom compact_simple_classification;
  4. elaborates it with the loop's lean-check.sh against the main checkout's compiled modules, after
     checking that main's HEAD is BASE and that every cited file in main's working tree has the BASE
     blob, and records the output in axiom-check.json beside this script.

What this is: a #print axioms listing from compiled .olean files. What it is not: a rebuild of the cited
modules or an independent replay of their proofs. The oleans are trusted to match their sources.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
MAIN = Path("/home/mischa/projects/PhysProof")
LEAN_CHECK = "/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["quaternions", "octonions", "g2"]
SCRATCH = ".scratch-work/DivisionAlgebraAxiomCheck.lean"
PURE = {"propext", "Classical.choice", "Quot.sound"}
# Cited declarations whose axiom list must contain the project axiom (the g2 page says lieDim is chosen
# through it). These double as controls: the instrument must be able to report a non-standard axiom.
EXPECTED_PROJECT_AXIOM = {"compact_simple_classification": "PhysProof.compact_simple_classification",
                          "lieDim": "PhysProof.compact_simple_classification"}
# Unnamed declarations, restated by a named theorem.
WITNESSES = {
    "instance : LieGroup (𝓡 3) ω QuaternionSphere": (
        "quaternionSphereLieGroupWitness",
        "theorem quaternionSphereLieGroupWitness :\n"
        "    LieGroup (𝓡 3) ω PhysProof.UnitaryBundleLift.QuaternionSphere := inferInstance"),
}


def git_show(path: str, rev: str = BASE) -> str:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout.decode()


def cited(sources_field: str) -> list[str]:
    names = []
    for part in sources_field.split("; "):
        m = re.fullmatch(r"(.*) \(line \d+\)", part)
        if m and not m.group(1).startswith("field "):
            names.append(m.group(1))
    return names


DECL = (r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial)[ \t]+)*"
        r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+((?:[\w.']+\.)?{name})"
        r"(?![\w'])")


def full_name(text: str, name: str) -> str:
    m = re.search(DECL.format(name=re.escape(name)), text, re.M)
    if not m:
        sys.exit(f"cannot locate {name}")
    stack: list[tuple[str, list[str]]] = []
    for line in text[:m.start()].split("\n"):
        if n := re.match(r"^namespace\s+(\S+)\s*$", line):
            stack.append(("ns", n.group(1).split(".")))
        elif re.match(r"^(?:noncomputable\s+)?section\b", line):
            stack.append(("sec", []))
        elif re.match(r"^end\b", line) and stack:
            stack.pop()
    prefix = [c for kind, comps in stack if kind == "ns" for c in comps]
    return ".".join(prefix + [m.group(1)])


def module_of(path: str) -> str:
    return path.removesuffix(".lean").replace("/", ".")


def main() -> int:
    main_head = subprocess.run(["git", "-C", str(MAIN), "rev-parse", "HEAD"], check=True, capture_output=True,
                               text=True).stdout.strip()
    rows, files = [], {}
    for i in IDS:
        receipt = json.loads((HERE / "reviews" / f"{i}.json").read_text())
        for s in receipt["evidence"]["sources"]:
            path = s["path_or_url"]
            if path.startswith("https://"):
                continue
            text = files.setdefault(path, git_show(path))
            for name in cited(s["lines_or_sections"]):
                decl = WITNESSES[name][0] if name in WITNESSES else full_name(text, name)
                rows.append({"entry": i, "source": path, "cited": name, "decl": decl})
    identical = {}
    for path in files:
        base_blob = subprocess.run(["git", "-C", str(WORKTREE), "rev-parse", f"{BASE}:{path}"], check=True,
                                   capture_output=True, text=True).stdout.strip()
        main_blob = subprocess.run(["git", "-C", str(MAIN), "hash-object", str(MAIN / path)], check=True,
                                   capture_output=True, text=True).stdout.strip()
        identical[path] = base_blob == main_blob
    if main_head != BASE or not all(identical.values()):
        print(json.dumps({"main_head": main_head, "identical": identical}, indent=1))
        sys.exit("main checkout does not match BASE; its compiled modules would not describe the cited sources")
    decls = list(dict.fromkeys(r["decl"] for r in rows))
    lines = [f"import {module_of(p)}" for p in files] + ["", "open scoped Manifold ContDiff", "",
             "-- Generated by META/glossary-new-concepts-2026-11-16/division-algebras/axiom-check.py; scratch only."]
    lines += [w[1] for w in WITNESSES.values()]
    lines += [f"#print axioms {d}" for d in decls]
    (WORKTREE / SCRATCH).parent.mkdir(exist_ok=True)
    (WORKTREE / SCRATCH).write_text("\n".join(lines) + "\n")
    cmd = [LEAN_CHECK, str(WORKTREE), SCRATCH]
    proc = subprocess.run(cmd, capture_output=True, text=True, cwd=WORKTREE, timeout=960)
    out = proc.stdout + proc.stderr
    found: dict[str, list[str]] = {}
    for m in re.finditer(r"'([^']+)' depends on axioms: \[(.*?)\]", out, re.S):
        found[m.group(1)] = [a.strip() for a in m.group(2).replace("\n", " ").split(",") if a.strip()]
    for m in re.finditer(r"'([^']+)' does not depend on any axioms", out):
        found[m.group(1)] = []
    problems = []
    for r in rows:
        r["axioms"] = found.get(r["decl"])
        expected = EXPECTED_PROJECT_AXIOM.get(r["cited"])
        if r["axioms"] is None:
            problems.append(f"no output for {r['decl']}")
        elif expected:
            r["expected_project_axiom"] = expected
            if expected not in r["axioms"]:
                problems.append(f"{r['decl']} lacks the expected {expected}")
        elif not set(r["axioms"]) <= PURE:
            problems.append(f"{r['decl']} uses {sorted(set(r['axioms']) - PURE)}")
    report = {
        "what": "#print axioms for every repository declaration cited by reviews/*.json, elaborated against the "
                "main checkout's compiled modules; not a rebuild or an independent proof replay",
        "base": BASE, "main_head": main_head, "cited_files_identical_in_main": identical,
        "command": " ".join(cmd), "exit_code": proc.returncode,
        "scratch_file": SCRATCH, "scratch_sha256": hashlib.sha256((WORKTREE / SCRATCH).read_bytes()).hexdigest(),
        "scratch_source": "\n".join(lines) + "\n",
        "pure_axioms": sorted(PURE), "expected_project_axiom": EXPECTED_PROJECT_AXIOM,
        "declarations_checked": len(decls), "rows": rows, "problems": problems, "output": out}
    (HERE / "axiom-check.json").write_text(json.dumps(report, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps({"exit_code": proc.returncode, "declarations_checked": len(decls), "rows": len(rows),
                      "problems": problems}, ensure_ascii=False))
    return 1 if proc.returncode or problems else 0


if __name__ == "__main__":
    sys.exit(main())

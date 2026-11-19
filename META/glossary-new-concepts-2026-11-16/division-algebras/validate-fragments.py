#!/usr/bin/env python3
"""Validate the three division-algebra glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/validate-fragments.py [--main /path/to/main]

Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py. Uses the repository's
own checkers (scripts/check-glossary-coverage.py, scripts/check-glossary-semantic.py and the popup
extractor of scripts/build-glossary.py, loaded without executing that generator's top level). The
existing catalogue and every Lean source are read from Git at BASE. Beyond the identity checks of
the precedent it adds:

  * claim probes: the page's statements about the tree (G₂ is Octonion.Aut, its compact-simple
    structure is a theorem, the octonion product is the stated formula) and its absence claims
    (no dimension-14 / rank / Lie-algebra-type / smooth / simply-connected / SO(7) theorem for G₂,
    no Hurwitz or Frobenius classification, no theorem linking the two quaternion encodings) are
    searches over PhysProof/ at BASE, each with a planted mutant that must make it fail;
  * exact rational arithmetic for the conventions and examples on the page (PhysProof's
    Cayley–Dickson product versus Baez's, the octonion example, the quaternion example, Hamilton's
    rules read from SU2Sphere's quatMul source), each with a negative control;
  * a collision check against the other wave-2 glossary branches (claude/gloss-*-2026-11-16),
    read through git refs at their current tips (recorded);
  * (repair round, 2026-11-18) every guard statement in the review receipts is a generated bracket
    that must match the guard lines of that file at BASE, re-derived here with independent code, and
    every cited declaration must have a clean row in axiom-check.json (the recorded #print axioms
    output of axiom-check.py; this script reads it and does not run Lean), each with mutants.

Nothing outside this directory is written; mutation controls run in a temporary directory that is
deleted afterwards. Writes validation.json beside this script and exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import hashlib
import importlib.util
import json
import random
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["quaternions", "octonions", "g2"]
LG = "PhysProof/Algebra/LieGroup/"
# Names in <code> that are Mathlib declarations, not repository declarations.
EXTERNAL_CODE = {"Quaternion ℝ"}
SIBLING_PATTERN = "refs/heads/claude/gloss-*-2026-11-16"


def load(name: str, path: Path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def popup_extractor():
    """Exec only the class/def nodes that build-glossary.py uses for popup text."""
    tree = ast.parse((WORKTREE / "scripts/build-glossary.py").read_text())
    keep = [n for n in tree.body if isinstance(n, (ast.Import, ast.ImportFrom))
            or (isinstance(n, (ast.ClassDef, ast.FunctionDef)) and n.name in {"Text", "PopupText", "plain",
                                                                               "definition_text"})]
    namespace: dict = {}
    exec(compile(ast.Module(body=keep, type_ignores=[]), "build-glossary-subset", "exec"), namespace)
    return namespace["definition_text"]


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(WORKTREE), *args], check=True, capture_output=True, text=True).stdout


def git_show(path: str, rev: str = BASE) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


# --------------------------------------------------------------------------- exact algebra

Q = tuple  # quaternion (re, i, j, k) with Fraction entries


def qmul(p: Q, q: Q) -> Q:
    a1, b1, c1, d1 = p
    a2, b2, c2, d2 = q
    return (a1 * a2 - b1 * b2 - c1 * c2 - d1 * d2, a1 * b2 + b1 * a2 + c1 * d2 - d1 * c2,
            a1 * c2 - b1 * d2 + c1 * a2 + d1 * b2, a1 * d2 + b1 * c2 - c1 * b2 + d1 * a2)


def qstar(p: Q) -> Q:
    return (p[0], -p[1], -p[2], -p[3])


def qadd(p: Q, q: Q) -> Q:
    return tuple(x + y for x, y in zip(p, q))


def qsub(p: Q, q: Q) -> Q:
    return tuple(x - y for x, y in zip(p, q))


def qnorm(p: Q) -> Fraction:
    return sum(x * x for x in p)


def physproof_mul(x, y):
    """Transcription of PhysProof.Octonion.mul: (x.1*y.1 - star y.2 * x.2, y.2*x.1 + x.2*star y.1)."""
    return (qsub(qmul(x[0], y[0]), qmul(qstar(y[1]), x[1])), qadd(qmul(y[1], x[0]), qmul(x[1], qstar(y[0]))))


def baez_mul(x, y):
    """Baez, The Octonions §2.2: (a,b)(c,d) = (ac - d b*, a* d + c b)."""
    (a, b), (c, d) = x, y
    return (qsub(qmul(a, c), qmul(d, qstar(b))), qadd(qmul(qstar(a), d), qmul(c, b)))


def sign_mutant_mul(x, y):
    """Mutant: the first component's minus sign flipped (split-octonion-like sign error)."""
    return (qadd(qmul(x[0], y[0]), qmul(qstar(y[1]), x[1])), qadd(qmul(y[1], x[0]), qmul(x[1], qstar(y[0]))))


def phi(x):
    return (x[0], qstar(x[1]))


def onorm(x) -> Fraction:
    return qnorm(x[0]) + qnorm(x[1])


def rand_q(rng: random.Random) -> Q:
    return tuple(Fraction(rng.randint(-9, 9), rng.randint(1, 4)) for _ in range(4))


def rand_o(rng: random.Random):
    return (rand_q(rng), rand_q(rng))


def algebra_checks() -> dict:
    rng = random.Random(20261118)
    triples = [(rand_o(rng), rand_o(rng), rand_o(rng)) for _ in range(300)]
    out: dict = {"samples": len(triples)}
    out["phi_intertwines_physproof_and_baez"] = all(
        phi(physproof_mul(x, y)) == baez_mul(phi(x), phi(y)) for x, y, _ in triples)
    out["control_identity_map_does_not_intertwine"] = any(
        physproof_mul(x, y) != baez_mul(x, y) for x, y, _ in triples)
    out["norm_multiplicative"] = all(onorm(physproof_mul(x, y)) == onorm(x) * onorm(y) for x, y, _ in triples)
    out["control_sign_mutant_breaks_norm"] = any(
        onorm(sign_mutant_mul(x, y)) != onorm(x) * onorm(y) for x, y, _ in triples)
    out["alternative_laws"] = all(
        physproof_mul(x, physproof_mul(x, y)) == physproof_mul(physproof_mul(x, x), y)
        and physproof_mul(physproof_mul(x, y), y) == physproof_mul(x, physproof_mul(y, y)) for x, y, _ in triples)
    out["nonassociative_on_samples"] = any(
        physproof_mul(physproof_mul(x, y), z) != physproof_mul(x, physproof_mul(y, z)) for x, y, z in triples)
    one, zero = Fraction(1), Fraction(0)
    Z = (zero,) * 4
    i, j, k = (zero, one, zero, zero), (zero, zero, one, zero), (zero, zero, zero, one)
    I, J, L = (i, Z), (j, Z), (Z, (one, zero, zero, zero))
    left, right = physproof_mul(physproof_mul(I, J), L), physproof_mul(I, physproof_mul(J, L))
    out["page_example_octonions"] = {"(ij)l": str(left), "i(jl)": str(right),
                                     "ok": left == (Z, k) and right == (Z, tuple(-t for t in k))}
    h = Fraction(1, 2)
    qv = (h, h, h, h)
    q3 = qmul(qmul(qv, qv), qv)
    out["page_example_quaternions"] = {"normSq": str(qnorm(qv)), "q^3": str(q3),
                                       "ok": qnorm(qv) == 1 and q3 == (-one, zero, zero, zero)}
    q2 = qmul(qv, qv)
    out["control_false_example_q_squared_is_minus_one"] = {"q^2": str(q2), "rejected": q2 != (-one, zero, zero, zero)}
    return out


def source_formula_checks(text_by_path: dict[str, str]) -> dict:
    """Bind the arithmetic model to the BASE source text."""
    oct_src = text_by_path[LG + "OctonionAutomorphism.lean"]
    mul_def = re.search(r"def mul \(x y : Space\) : Space :=\s*\n\s*(\(.*\))", oct_src)
    expected = "(x.1 * y.1 - star y.2 * x.2, y.2 * x.1 + x.2 * star y.1)"
    su2 = text_by_path[LG + "SU2Sphere.lean"]
    body = re.search(r"def quatMul \(x y : EuclideanSpace ℝ \(Fin 4\)\) : EuclideanSpace ℝ \(Fin 4\) :=\s*"
                     r"WithLp\.toLp 2\s*!\[(.*?)\]", su2, re.S)
    rules = {}
    if body:
        comps = [c.strip() for c in body.group(1).split(",")]
        code_ = [re.sub(r"([xy]) (\d)", r"\1[\2]", c) for c in comps]

        def quat_mul_src(x, y):
            return tuple(eval(c, {"x": x, "y": y}) for c in code_)  # noqa: S307 - text read from BASE
        e = [tuple(int(a == b) for a in range(4)) for b in range(4)]
        one_, i_, j_, k_ = e
        neg = lambda v: tuple(-t for t in v)
        rules = {"i*i=-1": quat_mul_src(i_, i_) == neg(one_), "j*j=-1": quat_mul_src(j_, j_) == neg(one_),
                 "k*k=-1": quat_mul_src(k_, k_) == neg(one_), "i*j=k": quat_mul_src(i_, j_) == k_,
                 "j*i=-k": quat_mul_src(j_, i_) == neg(k_),
                 "ijk=-1": quat_mul_src(quat_mul_src(i_, j_), k_) == neg(one_),
                 "agrees_with_model": all(quat_mul_src(a, b) == qmul(a, b) for a in e for b in e)}
    return {"octonion_mul_source": mul_def.group(1) if mul_def else None,
            "octonion_mul_matches_transcription_and_wikipedia_raw": bool(mul_def) and mul_def.group(1) == expected,
            "su2sphere_quatMul_hamilton_rules": rules,
            "ok": bool(mul_def) and mul_def.group(1) == expected and bool(rules) and all(rules.values())}


# --------------------------------------------------------------------------- claim probes over PhysProof/

# {G} is replaced per file by the names that denote the exceptional group there: PhysProof.G₂ and a bare
# G₂ not preceded by '.' (so the DynkinType constructor .G₂ is excluded), Octonion.Aut, and bare Aut in files
# that open namespace PhysProof.Octonion. Files that bind G₂ as a local variable ({G₁ G₂ : ...}) are excluded
# from the {G} patterns, because there G₂ is a different object (bundle groups, unitary groups).
ABSENCE_PATTERNS = {
    "dimension or finrank of G₂ / Aut": r"finrank[^\n]*{G}|{G}[^\n]*finrank|(?:dim|lieDim)[^\n]*{G}[^\n]*\b14\b",
    "rank 2, Cartan matrix or root system of type G₂": r"CartanMatrix\.G₂|RootSystem[^\n]*{G}|{G}[^\n]*\brank\b",
    "Lie algebra of G₂": r"(?:LieAlgebra|LieRing|lieAlgebra)[^\n]*(?:{G}|Octonion)|(?:{G}|Octonion)[^\n]*(?:LieAlgebra|LieRing)",
    "smooth / Lie-group structure on G₂ or Aut": r"\b(?:LieGroup|ChartedSpace|IsManifold|SmoothManifold)\b[^\n]*{G}",
    "simple connectivity of G₂ or Aut": r"SimplyConnectedSpace[^\n]*{G}",
    "homomorphism or embedding into SO(7)": r"(?:→\*|↪|≃\*)[^\n]*(?:SpecialOrthogonalGroup 7|orthogonalGroup \(Fin 7\))|imaginaryMatrix[^\n]*[Ii]njective",
    "Gleason–Yamabe as a declaration": r"^[ \t]*(?:theorem|lemma|def|axiom|structure|class)[ \t]+\S*(?:[Gg]leason|[Yy]amabe)",
    "Hurwitz classification as a declaration": r"^[ \t]*(?:theorem|lemma|def|axiom)[ \t]+\S*[Hh]urwitz",
    # Repair round: the g2 page no longer says "topologically simple"; neither that nor abstract simplicity is stated.
    "abstract simplicity (IsSimpleGroup) of G₂ or Aut": r"IsSimpleGroup[^\n]*{G}",
}
# Repair round: every normal-subgroup dichotomy (N = ⊥ ∨ N = ⊤) stated for Subgroup G₂ / Subgroup Aut must assume
# ConnectedSpace N. A dichotomy for closed (not necessarily connected) normal subgroups would be topological
# simplicity, which the g2 receipt says is not stated in-tree.
DICHOTOMY = re.compile(r"^[ \t]*(?:theorem|lemma)[ \t]+(\S+)(.*?):=", re.M | re.S)
G2_BINDER = re.compile(r"[({⦃]\s*(?:[^\s:(){}⦃⦄.]+\s+)*G₂(?:\s+[^\s:(){}⦃⦄.]+)*\s*:")


def strip_comments(text: str) -> str:
    """Remove Lean block comments (non-nested) and line comments, keeping line numbers."""
    text = re.sub(r"/-.*?-/", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    return re.sub(r"--[^\n]*", "", text)


def group_names(text: str) -> str | None:
    if G2_BINDER.search(text):
        return None
    names = [r"PhysProof\.G₂", r"(?<![.\w])G₂(?![\w])", r"Octonion\.Aut\b"]
    if "namespace PhysProof.Octonion" in text:
        names.append(r"(?<![.\w])Aut(?![\w])")
    return "(?:" + "|".join(names) + ")"


def lean_corpus(rev: str = BASE) -> dict[str, str]:
    paths = [p for p in git("ls-tree", "-r", "--name-only", rev, "PhysProof").split() if p.endswith(".lean")]
    blobs = {}
    # Batch read through cat-file for speed.
    proc = subprocess.run(["git", "-C", str(WORKTREE), "cat-file", "--batch"], input="".join(
        f"{rev}:{p}\n" for p in paths).encode(), capture_output=True, check=True)
    data, pos = proc.stdout, 0
    for p in paths:
        header_end = data.index(b"\n", pos)
        size = int(data[pos:header_end].split()[2])
        blobs[p] = data[header_end + 1: header_end + 1 + size].decode("utf-8", "replace")
        pos = header_end + 1 + size + 1
    return blobs


def claim_probes(corpus: dict[str, str]) -> dict:
    so = corpus.get(LG + "SOConnectivity.lean", "")
    positive = {
        "G₂ is defined as Octonion.Aut": bool(re.search(r"^def G₂ : Type := Octonion\.Aut\b", so, re.M)),
        "instCompactSimpleLieGroupG₂ is a theorem, not an axiom":
            bool(re.search(r"^theorem instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂ where", so, re.M))
            and not re.search(r"^axiom instCompactSimpleLieGroupG₂", so, re.M)
            and "assert_pure_kernel instCompactSimpleLieGroupG₂" in so,
        "normal_connected_eq_bot_or_top has no closedness hypothesis": bool(re.search(
            r"theorem normal_connected_eq_bot_or_top \(N : Subgroup Aut\)\s*\n\s*\[N\.Normal\] \[ConnectedSpace N\] : "
            r"N = ⊥ ∨ N = ⊤", corpus.get(LG + "OctonionAutomorphismSimple.lean", ""))),
        "center_aut_eq_bot states trivial center": "theorem center_aut_eq_bot : Subgroup.center Aut = ⊥" in
            corpus.get(LG + "OctonionAutomorphismGeneration.lean", ""),
        "imaginaryMatrix_det_eq_one": "theorem imaginaryMatrix_det_eq_one (g : Aut) : (imaginaryMatrix g).det = 1" in
            corpus.get(LG + "OctonionImaginaryAction.lean", ""),
        "quaternionAction kernel is the two diagonal signs": bool(re.search(
            r"quaternionAction \(A, B\) = 1 ↔\s*\n\s*\(A = 1 ∧ B = 1\) ∨ \(A = negativeIdentity ∧ B = negativeIdentity\)",
            corpus.get(LG + "SpecialUnitaryQuaternionAction.lean", ""))),
        "mulEquivSphere is SU(2) ≃* S3": "def mulEquivSphere : SpecialUnitaryGroup 2 ≃* S3" in
            corpus.get(LG + "SU2Sphere.lean", ""),
    }
    code = {p: strip_comments(t) for p, t in corpus.items()}
    excluded = sorted(p for p, t in code.items() if "G₂" in t and group_names(t) is None)
    absence_hits: dict[str, list] = {}
    for label, pattern in ABSENCE_PATTERNS.items():
        hits = []
        for path, text in code.items():
            names = group_names(text)
            if "{G}" in pattern and names is None:
                continue
            rx = re.compile(pattern.replace("{G}", names or "(?!)"), re.M)
            for m in rx.finditer(text):
                hits.append(f"{path}:{text.count(chr(10), 0, m.start()) + 1}")
        absence_hits[label] = hits[:10]
    # Where the numbers 14 and 2 do appear next to G₂: only as DynkinType label-table arms in CompactSimple.lean.
    label_lines = []
    for path, text in code.items():
        for n, line in enumerate(text.split("\n"), 1):
            if re.search(r"G₂", line) and re.search(r"\b14\b|(?:=>|=)\s*2\b", line):
                label_lines.append(f"{path}:{n}: {line.strip()}")
    label_ok = bool(label_lines) and all(
        row.startswith(LG + "CompactSimple.lean:") and re.search(r"\|\s*\.G₂\s*=>\s*(?:14|2)$", row)
        for row in label_lines)
    # Two quaternion encodings: no file uses SU2Sphere's quatMul together with Mathlib's Quaternion in code.
    linked = [p for p, t in code.items() if "quatMul" in t and re.search(r"Quaternion ℝ|ℍ\[ℝ\]|(?<![\w(])ℍ(?![\w\[])", t)]
    # Frobenius: declarations named *frobenius* exist (Perron–Frobenius); none may live in a file about
    # quaternions, octonions or division algebras.
    frob = [p for p, t in code.items()
            if re.search(r"^[ \t]*(?:theorem|lemma|def|axiom)[ \t]+\S*[Ff]robenius", t, re.M)
            and re.search(r"Quaternion|Octonion|division algebra|DivisionRing", t)]
    dichotomies, unconnected = [], []
    for path, text in code.items():
        names = group_names(text)
        if names is None:
            continue
        for m in DICHOTOMY.finditer(text):
            header = m.group(2)
            if re.search(r"Subgroup " + names, header) and re.search(r"=\s*⊥\s*∨[^\n]*=\s*⊤", header):
                dichotomies.append(f"{path}:{m.group(1)}")
                if "ConnectedSpace" not in header:
                    unconnected.append(f"{path}:{m.group(1)}")
    return {"positive": positive, "absence_hits": absence_hits, "files_binding_G2_as_a_variable": excluded,
            "G2_with_14_or_2_code_lines": label_lines, "G2_numbers_only_in_label_table": label_ok,
            "encodings_linked_in": linked, "frobenius_division_algebra_files": frob,
            "normal_dichotomies_for_G2": dichotomies, "normal_dichotomies_without_connectedness": unconnected,
            "ok": all(positive.values()) and not any(absence_hits.values()) and label_ok and not linked and not frob
            and bool(dichotomies) and not unconnected}


# --------------------------------------------------------------------------- guard and axiom statements
# Repair round (2026-11-18): the first receipts said "all six declarations carry assert_pure_kernel guards" and
# "all guarded by assert_pure_kernel or assert_no_sorry", which the sources did not support. Guard statements now
# appear only in a generated bracket, re-derived here with independent code, and every cited declaration must
# have a recorded #print axioms row in axiom-check.json.

GUARD_KINDS = {"assert_pure_kernel": "pure_kernel", "assert_no_sorry": "no_sorry", "assert_not_axiom": "not_axiom"}
PURE_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def cited_names(lines_or_sections: str) -> list[str]:
    out = []
    for part in lines_or_sections.split("; "):
        m = re.fullmatch(r"(.*) \(line \d+\)", part)
        if m and not m.group(1).startswith("field "):
            out.append(m.group(1))
    return out


def guards_named(text: str, name: str) -> set[str]:
    if " " in name:  # an unnamed declaration cited by its text cannot be a guard target
        return set()
    want = name.split(".")
    kinds = set()
    for line in text.split("\n"):
        tokens = line.split()
        if len(tokens) >= 2 and tokens[0] in GUARD_KINDS:
            target = tokens[1].split(".")
            if target[0] == "_root_":
                target = target[1:]
            if target[-len(want):] == want:
                kinds.add(GUARD_KINDS[tokens[0]])
    return kinds


def guard_claim_problems(receipts: dict[str, dict], corpus: dict[str, str]) -> list[str]:
    problems = []
    corpus_text = "\n".join(corpus.values())
    for entry_id, receipt in receipts.items():
        for s in receipt["evidence"]["sources"]:
            supports = s["supports"]
            brackets = re.findall(r"\[guards in this file: ([^\]]*)\]", supports)
            outside = re.sub(r"\[guards in this file: [^\]]*\]", "", supports)
            if re.search(r"guard", outside, re.I):
                problems.append(f"{entry_id}: free-text guard statement outside the generated bracket: "
                                f"{s['path_or_url']}")
            if s["path_or_url"].startswith("https://"):
                if brackets:
                    problems.append(f"{entry_id}: guard bracket on an external source")
                continue
            names = cited_names(s["lines_or_sections"])
            if len(brackets) != 1:
                if names or brackets:
                    problems.append(f"{entry_id}: expected one guard bracket for {s['path_or_url']}")
                continue
            claimed: dict[str, list[str]] = {}
            for part in brackets[0].split("; "):
                for prefix, key in (("assert_pure_kernel ", "pure"), ("assert_no_sorry only ", "no_sorry_only"),
                                    ("no guard in PhysProof/ names ", "tree_none"), ("no guard ", "none"),
                                    ("also assert_not_axiom ", "not_axiom")):
                    if part.startswith(prefix):
                        claimed[key] = part[len(prefix):].split(", ")
                        break
                else:
                    problems.append(f"{entry_id}: unparsed guard clause {part!r}")
            partition = claimed.get("pure", []) + claimed.get("no_sorry_only", []) + claimed.get("none", [])
            if sorted(partition) != sorted(names):
                problems.append(f"{entry_id}: guard bracket does not partition the cited names of {s['path_or_url']}")
            text = git_show(s["path_or_url"]).decode()
            for name in names:
                kinds = guards_named(text, name)
                actual = "pure" if "pure_kernel" in kinds else "no_sorry_only" if "no_sorry" in kinds else "none"
                if name not in claimed.get(actual, []):
                    problems.append(f"{entry_id}: {name} is '{actual}' in {s['path_or_url']} at BASE, "
                                    "but the receipt says otherwise")
                if ("not_axiom" in kinds) != (name in claimed.get("not_axiom", [])):
                    problems.append(f"{entry_id}: assert_not_axiom statement wrong for {name}")
            for name in claimed.get("tree_none", []):
                if name not in claimed.get("none", []) or guards_named(corpus_text, name):
                    problems.append(f"{entry_id}: tree-wide 'no guard' claim fails for {name}")
    return problems


def axiom_check_problems(receipts: dict[str, dict], axiom_report: dict) -> list[str]:
    problems = []
    if axiom_report.get("exit_code") != 0 or axiom_report.get("main_head") != BASE \
            or not all(axiom_report.get("cited_files_identical_in_main", {}).values()):
        problems.append("axiom check did not run cleanly against a main checkout at BASE")
    source = axiom_report.get("scratch_source", "")
    if hashlib.sha256(source.encode()).hexdigest() != axiom_report.get("scratch_sha256"):
        problems.append("recorded scratch source does not match its recorded hash")
    expected = axiom_report.get("expected_project_axiom", {})
    rows = {(r["entry"], r["source"], r["cited"]): r for r in axiom_report.get("rows", [])}
    for entry_id, receipt in receipts.items():
        for s in receipt["evidence"]["sources"]:
            if s["path_or_url"].startswith("https://"):
                continue
            for name in cited_names(s["lines_or_sections"]):
                row = rows.get((entry_id, s["path_or_url"], name))
                if row is None or row.get("axioms") is None:
                    problems.append(f"{entry_id}: no #print axioms row for {name} ({s['path_or_url']})")
                    continue
                if f"#print axioms {row['decl']}" not in source.split("\n"):
                    problems.append(f"{entry_id}: {row['decl']} not printed by the recorded scratch source")
                if name in expected:
                    if expected[name] not in row["axioms"]:
                        problems.append(f"{entry_id}: {name} should list {expected[name]}")
                elif not set(row["axioms"]) <= PURE_AXIOMS:
                    problems.append(f"{entry_id}: {name} uses {sorted(set(row['axioms']) - PURE_AXIOMS)}")
    if not any(name in expected and expected[name] in (r.get("axioms") or [])
               for (_, _, name), r in rows.items()):
        problems.append("no control row shows the instrument reporting a project axiom")
    return problems


# --------------------------------------------------------------------------- main


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    by_id = {e["id"]: e for e in mine}
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: no existing entry already carries these ids or terms.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)), sorted(existing_ids & set(IDS)))

    # 2. Collision of automatic matching vocabulary (prose and code), normalized as the browser does.
    def owners(entries: list[dict]) -> dict[str, set[str]]:
        owner: dict[str, set[str]] = {}
        for e in entries:
            for t in e.get("match_terms", []) + e.get("code_terms", []):
                owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
        return owner

    owner = owners(existing)
    collisions, internal = [], Counter()
    for e in mine:
        for t in e["match_terms"] + e.get("code_terms", []):
            k = cov.normalize_term(t)
            internal[k] += 1
            if k in owner:
                collisions.append({"entry": e["id"], "term": t, "existing_owner": sorted(owner[k])})
    dup = [k for k, n in internal.items() if n > 1]
    check("match-term-collisions", not collisions and not dup, {"collisions": collisions, "duplicates": dup,
                                                                 "terms_checked": sum(internal.values())})

    # 2b. Collisions with the other wave-2 glossary packages, read from their branch tips (read-only).
    sibling_rows, sibling_entries = [], []
    refs = git("for-each-ref", "--format=%(refname:short) %(objectname)", SIBLING_PATTERN).split("\n")
    for row in filter(None, refs):
        ref, sha = row.split()
        if "division-algebras" in ref:
            continue
        files = [f for f in git("ls-tree", "-r", "--name-only", sha, "META").split()
                 if "2026-11-16" in f and "/entries/" in f and f.endswith(".json")]
        ids = []
        for f in files:
            e = json.loads(git_show(f, sha))
            sibling_entries.append(e)
            ids.append(e["id"])
        sibling_rows.append({"ref": ref, "commit": sha, "entry_ids": ids})
    sib_owner = owners(sibling_entries)
    sib_collisions = [{"entry": e["id"], "term": t, "sibling_owner": sorted(sib_owner[cov.normalize_term(t)])}
                      for e in mine for t in e["match_terms"] + e.get("code_terms", [])
                      if cov.normalize_term(t) in sib_owner]
    sib_id_clash = sorted({e["id"] for e in sibling_entries} & set(IDS))
    check("sibling-package-collisions", not sib_collisions and not sib_id_clash,
          {"read_at": sibling_rows, "term_collisions": sib_collisions, "id_clashes": sib_id_clash,
           "note": "advisory snapshot of branch tips at run time; packages without committed fragments are not covered"})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced],
           "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})

    # 3c. The sparse worktree lacks the other entries' receipts, so the comparison above has thousands of
    #     environment-only baseline errors. Assemble a temporary root holding, from BASE, every file the
    #     catalogue's reviews and references point at (plus the glossary template), add this package, and
    #     audit the whole catalogue there: the baseline must be error-free and the insertion must stay so.
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        wanted = {"dashboard/src/html/glossary-template.html"}
        for e in existing:
            review = e.get("review") or {}
            receipt = review.get("receipt") or {}
            wanted.update(p for p in [receipt.get("path"), review.get("source")] + list(review.get("sources") or [])
                          + [s.get("path") for s in review.get("source_snapshots") or []]
                          + list(e.get("source_references") or [])
                          if isinstance(p, str) and not p.startswith("https://"))
        present = set(git("ls-tree", "-r", "--name-only", BASE).split("\n"))
        for rel in sorted(wanted & present):
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_bytes(git_show(rel))
        for snap_path in {s["path"] for e in mine for s in e["review"]["source_snapshots"]}:
            (root / snap_path).parent.mkdir(parents=True, exist_ok=True)
            (root / snap_path).write_bytes(git_show(snap_path))
        pkg = HERE.relative_to(WORKTREE)
        shutil.copytree(HERE, root / pkg, ignore=shutil.ignore_patterns("__pycache__"))
        full_base = cov.audit_entries(copy.deepcopy(existing), root)
        full_combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), root)
        check("assembled-root-full-catalogue-audit",
              not full_base["errors"] and not full_combined["errors"]
              and full_combined["evidence_bound_reviews"] == full_base["evidence_bound_reviews"] + len(IDS)
              and not (set(IDS) & set(full_combined["unreviewed_entries"])),
              {"files_assembled": len(wanted & present), "referenced_but_absent_at_base": len(wanted - present),
               "baseline_errors": len(full_base["errors"]), "combined_errors": len(full_combined["errors"]),
               "first_errors": full_combined["errors"][:5],
               "evidence_bound_before": full_base["evidence_bound_reviews"],
               "evidence_bound_after": full_combined["evidence_bound_reviews"],
               "entries_after": len(existing) + len(mine), "match_terms_after": full_combined["match_terms"],
               "code_terms_after": full_combined["code_terms"]})

    # 4. Version-2 binding of each fragment to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)

    # 5. Snapshot hashes equal the BASE blobs (and the main checkout's files when given).
    drift = []
    for e in mine:
        for snap in e["review"]["source_snapshots"]:
            base_digest = hashlib.sha256(git_show(snap["path"])).hexdigest()
            row = {"path": snap["path"], "recorded": snap["sha256"], "base": base_digest}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({row["recorded"], row["base"], row.get("main_worktree", row["base"])}) != 1:
                drift.append(row)
    check("snapshots-equal-base", not drift, drift)

    # 6. Popup definition extraction (the generator raises on a missing definition paragraph).
    popups = {}
    for e in mine:
        text = definition_text(e["html"])
        popups[e["id"]] = {"chars": len(text), "has_intuition": "Fidelity:" in text}
    check("popup-definition", all(p["chars"] > 200 and not p["has_intuition"] for p in popups.values()), popups)
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(p["chars"] <= base_max for p in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))],
           "new": {i: p["chars"] for i, p in popups.items()}})

    # 7. Semantic link lint: visible link text naming a catalogued concept must target that concept.
    catalog = sem.catalog_terms(existing + mine)

    def lint(html: str) -> list:
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write(html)
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=catalog)
        finally:
            Path(scratch).unlink()

    findings = lint("\n".join(e["html"] for e in mine))
    check("semantic-links", not findings, findings)

    # 8. Every repository declaration named in <code> exists in that entry's BASE sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = list(e["source_references"])
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name in EXTERNAL_CODE or name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                if any(name in p for p in local):
                    continue
                leaf = name.split(".")[-1]
                if not re.search(r"(?<![\w'])" + re.escape(leaf) + r"(?![\w'])", corpus):
                    missing.append({"entry": e["id"], "name": name})
        return missing

    unresolved = unresolved_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)
    check("code-names-resolve", not unresolved, {"unresolved": unresolved, "code_spans_checked": names_checked})

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family.
    tree = git("ls-tree", "-r", "--name-only", BASE, "PhysProof").split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<[^>]+>", " ", prose)
            bound = [snap["path"] for snap in e["review"]["source_snapshots"]]
            words = set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))
            for word in sorted(words):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                family = [t for t in stems if t.startswith(word)] if camel else []
                if family and not any(word in path for path in bound):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": word})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 9. Content-level claim probes over PhysProof/ at BASE.
    corpus = lean_corpus()
    probes = claim_probes(corpus)
    check("claim-probes", probes["ok"], probes)

    # 10. Exact arithmetic for conventions and examples, bound to the BASE source text.
    algebra = algebra_checks()
    formula = source_formula_checks(corpus)
    algebra_ok = (algebra["phi_intertwines_physproof_and_baez"] and algebra["control_identity_map_does_not_intertwine"]
                  and algebra["norm_multiplicative"] and algebra["control_sign_mutant_breaks_norm"]
                  and algebra["alternative_laws"] and algebra["nonassociative_on_samples"]
                  and algebra["page_example_octonions"]["ok"] and algebra["page_example_quaternions"]["ok"]
                  and algebra["control_false_example_q_squared_is_minus_one"]["rejected"])
    check("conventions-and-examples-exact", algebra_ok and formula["ok"], {"algebra": algebra, "source": formula})
    page_formula = r"$(a,b)(c,d)=(ac-d^*b,\,da+bc^*)$"
    check("page-formula-is-source-formula", page_formula in by_id["octonions"]["html"],
          {"page_formula": page_formula, "source": formula["octonion_mul_source"]})

    # 10b. Guard statements in the receipts match the guard lines at BASE; every cited declaration has a
    #      recorded #print axioms row (repair round).
    receipts = {e["id"]: json.loads((WORKTREE / e["review"]["receipt"]["path"]).read_text()) for e in mine}
    guard_problems = guard_claim_problems(receipts, corpus)
    check("guard-statements-match-source", not guard_problems,
          {"problems": guard_problems,
           "local_sources_checked": sum(1 for r in receipts.values() for s in r["evidence"]["sources"]
                                        if not s["path_or_url"].startswith("https://"))})
    axiom_report = json.loads((HERE / "axiom-check.json").read_text())
    axiom_problems = axiom_check_problems(receipts, axiom_report)
    check("cited-declarations-axiom-listed", not axiom_problems,
          {"problems": axiom_problems, "rows": len(axiom_report.get("rows", [])),
           "note": "reads the recorded output of axiom-check.py; does not run Lean"})

    # 11. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    m = copy.deepcopy(receipts)
    for s in m["quaternions"]["evidence"]["sources"]:
        if s["path_or_url"].endswith("SU2Sphere.lean"):
            s["supports"] = s["supports"].replace("assert_pure_kernel quatMul,", "assert_pure_kernel S3, quatMul,", 1)
            s["supports"] = s["supports"].replace("; no guard S3]", "]", 1)
    r = guard_claim_problems(m, corpus)
    control("guard-mutant: the quaternions receipt claims S3 carries assert_pure_kernel (the first version's error)",
            r, r)
    m = copy.deepcopy(receipts)
    src0 = m["octonions"]["evidence"]["sources"][0]
    src0["supports"] = src0["supports"].replace(" [guards in this file:",
                                                " All guarded by assert_pure_kernel. [guards in this file:", 1)
    r = guard_claim_problems(m, corpus)
    control("free-text-guard-mutant: 'All guarded by assert_pure_kernel' added beside the octonions bracket", r, r)
    m = copy.deepcopy(receipts)
    src0 = m["octonions"]["evidence"]["sources"][0]
    src0["supports"] = src0["supports"].replace("no guard Space, mul, one, normSq, finrank_space,",
                                                "no guard Space, mul, one, normSq,", 1)
    src0["supports"] = src0["supports"].replace("assert_pure_kernel normSq_mul,",
                                                "assert_pure_kernel finrank_space, normSq_mul,", 1)
    r = guard_claim_problems(m, corpus)
    control("guard-mutant: the octonions receipt moves finrank_space into the assert_pure_kernel list", r, r)
    planted = dict(corpus)
    planted["PhysProof/Algebra/LieGroup/OctonionGuards.lean"] = "assert_pure_kernel PhysProof.Octonion.mul_conj\n"
    r = guard_claim_problems(receipts, planted)
    control("tree-guard-mutant: plant a guard naming Octonion.mul_conj elsewhere in PhysProof/; the tree-wide "
            "'no guard' clause must fail", r, r)
    m = copy.deepcopy(axiom_report)
    for row in m["rows"]:
        if row["cited"] == "finrank_space":
            row["axioms"] = row["axioms"] + ["PhysProof.planted_axiom"]
    r = axiom_check_problems(receipts, m)
    control("axiom-mutant: finrank_space's recorded axioms gain a project axiom", r, r)
    m = copy.deepcopy(axiom_report)
    m["rows"] = [row for row in m["rows"] if row["cited"] != "instance : LieGroup (𝓡 3) ω QuaternionSphere"]
    r = axiom_check_problems(receipts, m)
    control("coverage-mutant: drop the QuaternionSphere LieGroup instance row from the axiom check", r, r)
    m = copy.deepcopy(axiom_report)
    for row in m["rows"]:
        if row["cited"] == "lieDim":
            row["axioms"] = sorted(PURE_AXIOMS)
    r = axiom_check_problems(receipts, m)
    control("axiom-mutant: lieDim recorded as pure although the g2 page says it rests on the axiom", r, r)
    m = copy.deepcopy(by_id["g2"])
    m["html"] = m["html"].replace("has trivial center and has no proper nontrivial connected normal subgroup",
                                  "topologically simple", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: restore 'topologically simple' in the g2 intuition after review",
            r["stale"] and m["html"] != by_id["g2"]["html"], r["stale"])

    m = copy.deepcopy(by_id["g2"]); m["match_terms"].append("Lie group")
    r = cov.audit_entries(copy.deepcopy(existing) + [m, by_id["quaternions"], by_id["octonions"]], WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "lie group" in e["detail"]]
    control("collision-mutant: add 'Lie group' to g2 (owned by lie-group-algebra)", hit, hit)

    m = copy.deepcopy(by_id["g2"]); m["match_terms"].append("G2")
    r = cov.audit_entries([m], WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "short-match-term"]
    control("short-term-mutant: add bare 'G2' to g2 match_terms", hit, hit)

    m = copy.deepcopy(by_id["g2"])
    m["html"] = m["html"].replace("Not proved for this group: dimension 14, ", "Proved for this group: dimension 14, ", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: g2 'Not proved for this group: dimension 14' -> 'Proved ...' after review",
            r["stale"] and m["html"] != by_id["g2"]["html"], r["stale"])

    m = copy.deepcopy(by_id["octonions"]); m["match_terms"] = m["match_terms"] + ["division algebra"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'division algebra' to octonions after review", r["stale"], r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["g2"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_bytes(git_show(rel) if rel.startswith("PhysProof/") else (WORKTREE / rel).read_bytes())
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: g2 receipt disposition edited after hashing (clean copy first)",
                r["errors"] and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        so = root / (LG + "SOConnectivity.lean")
        original = so.read_bytes()
        so.write_bytes(original + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to SOConnectivity.lean", r["stale"], r["stale"])
        reaxiom = original.decode().replace(
            "theorem instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂ where",
            "axiom instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂\ntheorem _was : CompactSimpleLieGroup G₂ where", 1)
        so.write_text(reaxiom)
        r = cov.review_freshness(e, root)
        mutated_corpus = dict(corpus); mutated_corpus[LG + "SOConnectivity.lean"] = reaxiom
        p = claim_probes(mutated_corpus)
        control("axiom-reintroduction-mutant: instCompactSimpleLieGroupG₂ becomes an axiom; review must go stale "
                "and the theorem probe must fail",
                r["stale"] and not p["positive"]["instCompactSimpleLieGroupG₂ is a theorem, not an axiom"],
                {"stale": r["stale"], "probe": p["positive"]["instCompactSimpleLieGroupG₂ is a theorem, not an axiom"]})

    planted = dict(corpus)
    planted["PhysProof/Algebra/LieGroup/G2Dimension.lean"] = (
        "theorem G₂_lieAlgebra_finrank : Module.finrank ℝ (LieAlgebraOf G₂) = 14 := by\n  sorry\n")
    p = claim_probes(planted)
    control("absence-mutant: plant a dimension-14 theorem for G₂; the 'not proved' probe must fail",
            p["absence_hits"]["dimension or finrank of G₂ / Aut"], p["absence_hits"]["dimension or finrank of G₂ / Aut"])
    planted = dict(corpus)
    planted["PhysProof/Algebra/LieGroup/QuaternionBridge.lean"] = (
        "def toMathlib (x : EuclideanSpace ℝ (Fin 4)) : Quaternion ℝ := ⟨x 0, x 1, x 2, x 3⟩\n"
        "theorem toMathlib_mul (x y) : toMathlib (quatMul x y) = toMathlib x * toMathlib y := by sorry\n")
    p = claim_probes(planted)
    control("absence-mutant: plant a quatMul/Mathlib-ℍ bridge; the 'no in-tree link' probe must fail",
            p["encodings_linked_in"], p["encodings_linked_in"])
    planted = dict(corpus)
    planted["PhysProof/Algebra/Octonion/Hurwitz.lean"] = (
        "theorem hurwitz_normed_division (A : Type) : True := trivial -- Octonion classification\n")
    p = claim_probes(planted)
    control("absence-mutant: plant a Hurwitz declaration; the 'not formalized' probe must fail",
            p["absence_hits"]["Hurwitz classification as a declaration"],
            p["absence_hits"]["Hurwitz classification as a declaration"])
    planted = dict(corpus)
    planted["PhysProof/Algebra/LieGroup/OctonionClosedNormal.lean"] = (
        "namespace PhysProof.Octonion\n"
        "theorem normal_closed_eq_bot_or_top (N : Subgroup Aut) [N.Normal]\n"
        "    (hN : IsClosed (N : Set Aut)) : N = ⊥ ∨ N = ⊤ := by\n  sorry\nend PhysProof.Octonion\n")
    p = claim_probes(planted)
    control("absence-mutant: plant a closed-normal-subgroup dichotomy for Aut (topological simplicity); the "
            "'connected normal subgroups only' probe must fail",
            p["normal_dichotomies_without_connectedness"], p["normal_dichotomies_without_connectedness"])

    m = copy.deepcopy(by_id["g2"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("SOConnectivity.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop SOConnectivity.lean from the g2 snapshots", r, r)
    m = copy.deepcopy(by_id["quaternions"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("SU2Sphere.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop SU2Sphere.lean from the quaternions snapshots", r, r)

    f = lint('<a href="#lie-group-algebra">compact simple Lie group</a>')
    control("semantic-mutant: 'compact simple Lie group' linked to #lie-group-algebra", f, f)

    m = copy.deepcopy(by_id["g2"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat the first g2 scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by_id["octonions"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the octonions entry-definition paragraph", hit, hit)

    m = copy.deepcopy(by_id["g2"]); m["html"] = m["html"].replace("center_aut_eq_bot", "center_aut_eq_top", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent center_aut_eq_top in g2", r, r)

    m = copy.deepcopy(by_id["octonions"])
    m["html"] = m["html"].replace(page_formula, r"$(a,b)(c,d)=(ac-db^*,\,a^*d+cb)$", 1)
    control("formula-mutant: octonions page shows Baez's formula as PhysProof's mul",
            page_formula not in m["html"], {"page_formula_present": page_formula in m["html"]})

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 12. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        reach = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: reach["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = reach["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f"{sum(c['rejected'] for c in controls)}/{len(controls)}",
                      "popup_chars": {i: p["chars"] for i, p in popups.items()},
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

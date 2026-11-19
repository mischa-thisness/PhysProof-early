#!/usr/bin/env python3
"""Validate the four new entangled-state glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/entangled-states/validate-fragments.py \
      [--main /path/to/main/checkout] [--siblings /path/to/worktrees/parent]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of
scripts/build-glossary.py, loaded without executing that generator's top level).
The existing catalogue is read from Git at BASE. Nothing outside this directory is
written; mutation controls run in a temporary directory that is deleted afterwards.

Beyond the precedent package (META/glossary-new-concepts-2026-11-15/validate-fragments.py)
this validator adds:
  * a Python port of the browser matcher (dashboard/src/lib/glossary-tooltips.js) to check
    which entry each phrase resolves to, including 'parent Hamiltonian' versus 'Hamiltonian';
  * exact integer recomputations of the definition-level claims the pages make
    (Bell marginals, the four-qutrit perfect tensor, the cluster-vector identification,
    equal two-site marginals of the cluster vector and its partner), each with negative controls;
  * a read-only collision check against the other wave-2 glossary packages found beside this worktree.
Writes validation.json beside this script and exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import glob
import hashlib
import importlib.util
import itertools
import json
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent.parent
OUT_REL = "META/glossary-new-concepts-2026-11-16/entangled-states"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["maximally-entangled-state", "perfect-tensor", "cluster-state", "parent-hamiltonian"]
# Names in <code> that are not repository declarations (none are needed by these four entries).
EXTERNAL_CODE: set[str] = set()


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


def git_show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


# --------------------------------------------------------------------------- browser matcher port

def make_matcher(entries: list[dict]):
    """Port of createGlossaryMatcher (dashboard/src/lib/glossary-tooltips.js at BASE).

    Same normalization, ambiguity rule (a key owned by two ids gets no definition),
    longest-first alternation, case sensitivity for code terms and all-caps acronyms,
    and letter/digit/underscore boundaries. Python's \\w stands in for [\\p{L}\\p{N}_]."""
    def normalize(value: str) -> str:
        value = re.sub(r"[‐-―−]", "-", __import__("unicodedata").normalize("NFC", value))
        value = re.sub(r"\s*-\s*", "-", value)
        return re.sub(r"\s+", " ", value).strip().lower()

    def compile_(code: bool):
        terms: dict[str, dict] = {}
        for entry in entries:
            prose = entry.get("match_terms") if isinstance(entry.get("match_terms"), list) else [entry["title"]]
            names = [(t, False) for t in prose]
            if code and isinstance(entry.get("code_terms"), list):
                names += [(t, True) for t in entry["code_terms"]]
            for value, exact in names:
                if not isinstance(value, str) or len(value.strip()) < 2 or re.search(r"[$<>]", value):
                    continue
                term = __import__("unicodedata").normalize("NFC", value).strip()
                key = normalize(term)
                prev = terms.get(key)
                if prev and prev["id"] != entry["id"]:
                    terms[key] = {"id": None}
                elif not prev:
                    terms[key] = {"id": entry["id"], "term": term,
                                  "case": exact or bool(re.fullmatch(r"[A-Z][A-Z0-9]+", term))}
        choices = sorted((t for t in terms.values() if t["id"]), key=lambda t: (-len(t["term"]), t["term"]))

        def piece(term: str) -> str:
            parts = re.split(r"(\s+|[-‐-―−])", term)
            return "".join(r"\s+" if re.fullmatch(r"\s+", p) else
                           r"\s*[-‐-―−]\s*" if re.fullmatch(r"[-‐-―−]", p)
                           else re.escape(p) for p in parts)
        pattern = "|".join(piece(t["term"]) for t in choices)
        regex = re.compile(r"(?<!\w)(?:" + pattern + r")(?!\w)", re.I) if pattern else None

        def find(text: str) -> list[tuple[str, str | None]]:
            out = []
            if not regex:
                return out
            for m in regex.finditer(text):
                t = terms.get(normalize(m.group(0)))
                if not t or not t["id"] or (t["case"] and m.group(0) != t["term"]):
                    out.append((m.group(0), None))
                    continue
                out.append((m.group(0), t["id"]))
            return out
        return find
    return compile_(False), compile_(True)


# --------------------------------------------------------------------------- exact linear algebra on kets

def marginal(vec: dict[tuple, int], keep: tuple[int, ...]) -> dict[tuple, Fraction]:
    """Reduced density matrix on the kept positions of an (unnormalized) integer ket."""
    norm = sum(abs(a) ** 2 for a in vec.values())
    rho: dict[tuple, Fraction] = {}
    for x, a in vec.items():
        for y, b in vec.items():
            if all(x[i] == y[i] for i in range(len(x)) if i not in keep):
                k = (tuple(x[i] for i in keep), tuple(y[i] for i in keep))
                rho[k] = rho.get(k, Fraction(0)) + Fraction(a * b, norm)
    return {k: v for k, v in rho.items() if v != 0}


def is_maximally_mixed(rho: dict[tuple, Fraction], dim: int) -> bool:
    return (all(k[0] == k[1] for k in rho) and len(rho) == dim
            and all(v == Fraction(1, dim) for v in rho.values()))


def proportional(u: dict[tuple, int], v: dict[tuple, int]) -> bool:
    """u = c v for some c > 0 (both integer kets on the same index set)."""
    keys = set(u) | set(v)
    ratio = None
    for k in keys:
        a, b = u.get(k, 0), v.get(k, 0)
        if (a == 0) != (b == 0):
            return False
        if a:
            r = Fraction(a, b)
            if ratio is None:
                ratio = r
            elif r != ratio:
                return False
    return ratio is not None and ratio > 0


def hadamard_on(vec: dict[tuple, int], site: int) -> dict[tuple, int]:
    """Unnormalized Hadamard [[1,1],[1,-1]] on one qubit."""
    out: dict[tuple, int] = {}
    for x, a in vec.items():
        for y in (0, 1):
            z = x[:site] + (y,) + x[site + 1:]
            out[z] = out.get(z, 0) + a * (-1 if x[site] == 1 and y == 1 else 1)
    return {k: v for k, v in out.items() if v}


def concept_checks() -> tuple[dict, list[dict]]:
    """Recompute the definition-level claims the four pages make; return results and negative controls."""
    res: dict = {}
    neg: list[dict] = []
    # Bell states: (|00>+|11>), (|00>-|11>), (|01>+|10>), (|01>-|10>) (unnormalized integer kets).
    bell = {"Phi+": {(0, 0): 1, (1, 1): 1}, "Phi-": {(0, 0): 1, (1, 1): -1},
            "Psi+": {(0, 1): 1, (1, 0): 1}, "Psi-": {(0, 1): 1, (1, 0): -1}}
    res["bell_marginals_maximally_mixed"] = {n: [is_maximally_mixed(marginal(v, (i,)), 2) for i in (0, 1)]
                                             for n, v in bell.items()}
    gram = {(a, b): sum(bell[a].get(k, 0) * bell[b].get(k, 0) for k in itertools.product((0, 1), repeat=2))
            for a in bell for b in bell}
    res["bell_orthogonal_basis"] = all((gram[(a, b)] == 0) == (a != b) for a, b in gram)
    prod_ok = is_maximally_mixed(marginal({(0, 0): 1}, (0,)), 2)
    neg.append({"name": "concept: product |00> is not maximally entangled", "rejected": not prod_ok})

    # Perfect tensor: amplitude on (a, b, a+b, a+2b) mod 3.
    def code_state(f):
        return {(a, b) + f(a, b): 1 for a in range(3) for b in range(3)}
    tensor = code_state(lambda a, b: ((a + b) % 3, (a + 2 * b) % 3))

    def perfect(vec) -> dict:
        pairs = {str(p): is_maximally_mixed(marginal(vec, p), 9) for p in itertools.combinations(range(4), 2)}
        singles = {str(s): is_maximally_mixed(marginal(vec, (s,)), 3) for s in range(4)}
        return {"pairs": pairs, "singles": singles,
                "perfect": all(pairs.values()) and all(singles.values())}
    res["four_qutrit_tensor"] = perfect(tensor)
    ghz3 = {(j, j, j, j): 1 for j in range(3)}
    g = perfect(ghz3)
    neg.append({"name": "concept: qutrit GHZ (|0000>+|1111>+|2222>) is not perfect (single sites uniform, pairs not)",
                "rejected": not g["perfect"], "observed": {"singles_uniform": all(g["singles"].values()),
                                                           "pairs_uniform": g["pairs"]}})
    mutant = code_state(lambda a, b: ((a + b) % 3, (a + b) % 3))
    m = perfect(mutant)
    neg.append({"name": "concept: mutant tensor (a,b,a+b,a+b) is not perfect", "rejected": not m["perfect"],
                "observed": m["pairs"]})

    # Cluster: in-tree vector in F,G,H,K order: sum_{a,b} (-1)^{ab} |a a b b>.
    intree = {(a, a, b, b): (-1 if a == 1 and b == 1 else 1) for a in (0, 1) for b in (0, 1)}
    # Chain graph state F-G-H-K: CZ on (0,1),(1,2),(2,3) applied to |++++>.
    chain = {x: (-1) ** (x[0] * x[1] + x[1] * x[2] + x[2] * x[3]) for x in itertools.product((0, 1), repeat=4)}
    hk = hadamard_on(hadamard_on(chain, 0), 3)
    res["cluster_equals_chain_after_H_on_F_and_K"] = proportional(hk, intree)
    gh = hadamard_on(hadamard_on(chain, 1), 2)
    neg.append({"name": "concept: Hadamards on G and H instead of F and K do not give the in-tree vector",
                "rejected": not proportional(gh, intree)})
    ghz4 = {(0, 0, 0, 0): 1, (1, 1, 1, 1): 1}
    neg.append({"name": "concept: the four-qubit GHZ vector is not the in-tree cluster vector",
                "rejected": not proportional(ghz4, intree)})
    # Circuit: Bell(F,G) x Bell(H,K) then CZ(G,H) prepares the in-tree vector.
    bellpair = {(a, a, b, b): 1 for a in (0, 1) for b in (0, 1)}
    after_cz = {x: a * (-1 if x[1] == 1 and x[2] == 1 else 1) for x, a in bellpair.items()}
    res["bell_bell_cz_prepares_cluster"] = proportional(after_cz, intree)
    # Parent obstruction: partner (0000 + 0011 - 1100 + 1111)/2 has the same 1- and 2-site marginals.
    partner = {(0, 0, 0, 0): 1, (0, 0, 1, 1): 1, (1, 1, 0, 0): -1, (1, 1, 1, 1): 1}
    orth = sum(intree.get(k, 0) * partner.get(k, 0) for k in set(intree) | set(partner))
    small = {str(s): marginal(intree, s) == marginal(partner, s)
             for r in (1, 2) for s in itertools.combinations(range(4), r)}
    res["cluster_partner_orthogonal"] = orth == 0
    res["cluster_partner_equal_one_and_two_site_marginals"] = small
    # The partner is Z_F (equally Z_G) applied to the cluster vector, so marginals on site sets missing F or G
    # agree; those containing both F and G must differ, which is what lets the in-tree FGH-supported terms
    # of the three-site parent separate the two vectors.
    three = {str(s): marginal(intree, s) == marginal(partner, s) for s in itertools.combinations(range(4), 3)}
    neg.append({"name": "concept: the F,G-containing three-site marginals (FGH, FGK) of cluster and partner differ",
                "rejected": not three["(0, 1, 2)"] and not three["(0, 1, 3)"], "observed": three})
    ok = (all(all(v) for v in res["bell_marginals_maximally_mixed"].values()) and res["bell_orthogonal_basis"]
          and res["four_qutrit_tensor"]["perfect"] and res["cluster_equals_chain_after_H_on_F_and_K"]
          and res["bell_bell_cz_prepares_cluster"] and res["cluster_partner_orthogonal"]
          and all(small.values()))
    res["ok"] = ok
    return res, neg


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    parser.add_argument("--siblings", type=Path, default=None,
                        help="directory holding the other wave-2 worktrees, read-only")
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

    # 1. Premise: no existing entry already carries these ids.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)), sorted(existing_ids & set(IDS)))

    # 2. Collision of automatic matching vocabulary (prose and code), normalized as the browser does.
    owner: dict[str, set[str]] = {}
    for e in existing:
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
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

    # 2b. Other wave-2 glossary packages (read-only, whatever exists beside this worktree now).
    sibling_rows = []
    if args.siblings:
        for path in sorted(glob.glob(str(args.siblings / "claude-gloss-*/META/glossary-*-2026-11-16/*/entries/*.json"))):
            if str(HERE) in str(Path(path).resolve()):
                continue
            try:
                e = json.loads(Path(path).read_text())
            except (OSError, ValueError):
                continue
            sibling_rows.append({"worktree": Path(path).relative_to(args.siblings).parts[0], "id": e.get("id"),
                                 "terms": e.get("match_terms", []) + e.get("code_terms", [])})
        sib_owner: dict[str, set[str]] = {}
        for row in sibling_rows:
            for t in row["terms"]:
                sib_owner.setdefault(cov.normalize_term(t), set()).add(row["id"])
        sib_hits = [{"entry": e["id"], "term": t, "sibling_owner": sorted(sib_owner[cov.normalize_term(t)])}
                    for e in mine for t in e["match_terms"] + e.get("code_terms", [])
                    if cov.normalize_term(t) in sib_owner]
        id_hits = sorted({row["id"] for row in sibling_rows} & set(IDS))
        check("wave2-sibling-collisions", not sib_hits and not id_hits,
              {"sibling_fragments_read": len(sibling_rows), "term_collisions": sib_hits, "id_collisions": id_hits,
               "sibling_ids": sorted({f'{row["worktree"]}:{row["id"]}' for row in sibling_rows})})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})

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
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write("\n".join(e["html"] for e in mine))
        scratch = handle.name
    try:
        findings = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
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

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family
    #     (same rule as the precedent's check 8b).
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}
    aliases = {"HaPPY": "Foundations/Pregeometry/TensorNetwork.lean"}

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
                needle = aliases.get(word) or (word if family else None)
                if needle and not any(needle in path for path in bound):
                    found.append({"entry": e["id"], "mention": word, "needs_bound_source_matching": needle})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 8c. Every page that names the area-law target binds GridAreaLaw.lean, so closing the target
    #     (removing its sorry) makes those reviews stale.
    area = [e["id"] for e in mine if "uniform_area_law_unconditional" in e["html"]
            and not any(s["path"].endswith("Targets/GridAreaLaw.lean") for s in e["review"]["source_snapshots"])]
    check("area-law-sentences-bound", not area, {"unbound": area,
          "pages_naming_target": [e["id"] for e in mine if "uniform_area_law_unconditional" in e["html"]]})

    # 9. Browser-matcher port: which entry does each phrase resolve to once the fragments are inserted?
    prose_find, code_find = make_matcher(existing + mine)
    probes = [
        ("a parent Hamiltonian of the cluster vector", "parent Hamiltonian", "parent-hamiltonian", False),
        ("the Hamiltonian generates time evolution", "Hamiltonian", "hamiltonian", False),
        ("a quantum Hamiltonian", "quantum Hamiltonian", "hamiltonian", False),
        ("a maximally entangled state across the cut", "maximally entangled state", "maximally-entangled-state", False),
        ("an entangled state of two qubits", "entangled state", "entanglement", False),
        ("prepare a Bell pair on an edge", "Bell pair", "maximally-entangled-state", False),
        ("measure in the Bell basis", "Bell basis", "maximally-entangled-state", False),
        ("Bell’s theorem forbids local hidden variables", "Bell’s theorem", "bell-theorem", False),
        ("the four-qubit cluster state", "cluster state", "cluster-state", False),
        ("a graph state on a chain", "graph state", "cluster-state", False),
        ("the cluster property of the vacuum", "cluster property", "clustering-of-correlations", False),
        ("a convergent cluster expansion", "cluster expansion", "cluster-expansion", False),
        ("the GHZ state has positive I3", "GHZ state", "ghz", False),
        ("a four-qutrit perfect tensor", "perfect tensor", "perfect-tensor", False),
        ("an absolutely maximally entangled state", "absolutely maximally entangled state", "perfect-tensor", False),
        ("a tensor network contraction", "tensor network", "tensor-network", False),
        ("the HaPPY code record", "HaPPY code", "tensor-network", False),
        ("parentHamiltonian", "parentHamiltonian", "parent-hamiltonian", True),
        ("threeBoxClusterState", "threeBoxClusterState", "cluster-state", True),
        ("FourQutritPerfectTensor", "FourQutritPerfectTensor", "perfect-tensor", True),
        ("edgeBellState", "edgeBellState", "maximally-entangled-state", True),
    ]
    probe_rows, probe_bad = [], []
    for text, phrase, want, is_code in probes:
        hits = (code_find if is_code else prose_find)(text)
        got = [h for h in hits if h[0].lower() == phrase.lower()]
        row = {"text": text, "phrase": phrase, "expected": want, "observed": got[0][1] if got else None,
               "all_hits": hits}
        probe_rows.append(row)
        if row["observed"] != want:
            probe_bad.append(row)
    # Lowercase prose mentions of a code term must not trigger it (code terms are case-sensitive).
    neg_code = code_find("parenthamiltonian and parentHamiltonian_gap")
    probe_rows.append({"text": "parenthamiltonian and parentHamiltonian_gap", "expected": "no parent-hamiltonian hit",
                       "observed": neg_code})
    if any(h[1] == "parent-hamiltonian" for h in neg_code):
        probe_bad.append({"case-or-boundary": neg_code})
    check("matcher-resolution", not probe_bad, {"probes": probe_rows, "failures": probe_bad})

    # 10. Exact recomputation of the definition-level claims.
    concepts, concept_negatives = concept_checks()
    report["concept_checks"] = concepts
    check("concept-recomputation", concepts["ok"], {k: v for k, v in concepts.items() if k != "ok"})

    # 11. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    def with_mutant(entry_id: str, mutant: dict) -> list[dict]:
        return copy.deepcopy(existing) + [mutant if e["id"] == entry_id else copy.deepcopy(e) for e in mine]

    m = copy.deepcopy(by_id["parent-hamiltonian"]); m["match_terms"].append("Hamiltonian")
    r = cov.audit_entries(with_mutant("parent-hamiltonian", m), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "hamiltonian"]
    control("collision-mutant: add bare 'Hamiltonian' to parent-hamiltonian", bool(hit), hit)
    pf, _ = make_matcher([e for e in existing] + [m if e["id"] == m["id"] else e for e in mine])
    amb = pf("the Hamiltonian generates time evolution")
    control("matcher-mutant: with that collision, bare 'Hamiltonian' loses its popup (ambiguous)",
            any(h[1] is None for h in amb) or not amb, amb)

    m = copy.deepcopy(by_id["maximally-entangled-state"]); m["match_terms"].append("entangled state")
    r = cov.audit_entries(with_mutant("maximally-entangled-state", m), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "entangled state"]
    control("collision-mutant: add 'entangled state' to maximally-entangled-state", bool(hit), hit)

    m = copy.deepcopy(by_id["cluster-state"]); m["match_terms"].append("cluster property")
    r = cov.audit_entries(with_mutant("cluster-state", m), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "cluster property"]
    control("collision-mutant: add 'cluster property' to cluster-state", bool(hit), hit)

    m = copy.deepcopy(by_id["perfect-tensor"])
    m["html"] = m["html"].replace(r"$|A|\le|A^c|$", r"$|A|\ge|A^c|$", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: perfect-tensor |A| <= |A^c| flipped to >= after review",
            m["html"] != by_id["perfect-tensor"]["html"] and bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by_id["cluster-state"]); m["match_terms"] = m["match_terms"] + ["cluster"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add bare 'cluster' to cluster-state after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for e in mine:
            for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
                (root / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(WORKTREE / rel, root / rel)
        clean = {e["id"]: cov.review_freshness(e, root) for e in mine}
        clean_ok = all(c["bound"] and not c["errors"] and not c["stale"] for c in clean.values())

        e = by_id["cluster-state"]
        receipt_path = root / e["review"]["receipt"]["path"]
        original = receipt_path.read_bytes()
        receipt_path.write_text(original.decode().replace("new-source-reviewed-concept", "source-verified"))
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: cluster-state receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean_ok, {"clean_copy_all_bound": clean_ok, "tampered": r["errors"][:2]})
        receipt_path.write_bytes(original)

        e = by_id["parent-hamiltonian"]
        src = root / "PhysProof/Physics/Quantum/GridParentHamiltonian.lean"
        before = src.read_bytes()
        src.write_bytes(before + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to GridParentHamiltonian.lean", bool(r["stale"]), r["stale"])
        src.write_bytes(before)

        e = by_id["perfect-tensor"]
        happy = root / "PhysProof/Foundations/Pregeometry/TensorNetwork.lean"
        before = happy.read_bytes()
        happy.write_text(before.decode().replace(
            "opaque IsPerfectHaPPY", "def IsPerfectHaPPY (numBulk numBoundary bondDim : ℕ) : Prop := True\n-- was: opaque IsPerfectHaPPY", 1))
        r = cov.review_freshness(e, root)
        control("happy-discharge-mutant: replace the opaque IsPerfectHaPPY; perfect-tensor review must go stale",
                happy.read_bytes() != before and bool(r["stale"]), r["stale"])
        happy.write_bytes(before)

        area_src = root / "PhysProof/Targets/GridAreaLaw.lean"
        before = area_src.read_bytes()
        text = before.decode()
        marker = "theorem uniform_area_law_unconditional : UniformAreaLaw := by"
        start = text.index(marker)
        stop = text.index("sorry", start) + len("sorry")
        area_src.write_text(text[:start] + marker + "\n  exact closed_by_mutant" + text[stop:])
        stale = {i: cov.review_freshness(by_id[i], root)["stale"] for i in ("maximally-entangled-state", "parent-hamiltonian")}
        control("area-law-closure-mutant: replace the target's sorry; both pages saying 'remains open' must go stale",
                all(stale.values()), stale)
        area_src.write_bytes(before)

    m = copy.deepcopy(by_id["maximally-entangled-state"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("GridMaximalCut.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop GridMaximalCut.lean from the maximally-entangled-state snapshots", bool(r), r)

    m = copy.deepcopy(by_id["parent-hamiltonian"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("GridAreaLaw.lean")]
    area_bad = [x["id"] for x in [m] if "uniform_area_law_unconditional" in x["html"]
                and not any(s["path"].endswith("Targets/GridAreaLaw.lean") for s in x["review"]["source_snapshots"])]
    control("area-binding-mutant: drop GridAreaLaw.lean from the parent-hamiltonian snapshots", bool(area_bad), area_bad)

    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#entanglement">maximally entangled state</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'maximally entangled state' linked to #entanglement", bool(f), f)

    m = copy.deepcopy(by_id["parent-hamiltonian"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one parent-hamiltonian scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by_id["cluster-state"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the cluster-state entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(by_id["parent-hamiltonian"])
    m["html"] = m["html"].replace("threeBoxCluster_twoBody_not_uniqueGround", "threeBoxCluster_threeBody_not_uniqueGround", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent threeBoxCluster_threeBody_not_uniqueGround", bool(r), r)

    for neg in concept_negatives:
        control(neg["name"], neg["rejected"], neg.get("observed", "recomputed"))

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 12. Advisory coverage records: adding the new ids to three existing source domains resolves and
    #     introduces no mapping errors (the integrator decides whether to merge them).
    advisory = {"PhysProof/Physics/Quantum": ["maximally-entangled-state", "parent-hamiltonian"],
                "PhysProof/Foundations/Pregeometry": ["perfect-tensor"],
                "PhysProof/Targets": ["maximally-entangled-state", "cluster-state", "parent-hamiltonian"]}
    mapping = json.loads(git_show("dashboard/src/data/glossary-coverage.json"))
    ids_after = existing_ids | set(IDS)
    inventory = cov.discover(WORKTREE)
    before = cov.audit_mapping(copy.deepcopy(mapping), ids_after, inventory, WORKTREE)
    merged = copy.deepcopy(mapping)
    for path, terms in advisory.items():
        merged["source_domains"][path]["terms"] = merged["source_domains"][path]["terms"] + terms
    after = cov.audit_mapping(merged, ids_after, inventory, WORKTREE)
    added = error_keys(after) - error_keys(before)
    check("coverage-advisory", not added and all(t in ids_after for ts in advisory.values() for t in ts),
          {"advisory_source_domain_terms": advisory, "added_errors": [list(k) for k in added],
           "hard_coverage_errors_before": sum(error_keys(before).values()),
           "hard_coverage_errors_after": sum(error_keys(after).values())})
    report["advisory_source_domain_terms"] = advisory

    # 13. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_reach_neighbours"] = {i: corpus["term_occurrences"].get(i, 0)
                                             for i in ("entanglement", "hamiltonian", "ghz", "tensor-network",
                                                       "clustering-of-correlations", "cluster-expansion")}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f'{sum(c["rejected"] for c in controls)}/{len(controls)}',
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

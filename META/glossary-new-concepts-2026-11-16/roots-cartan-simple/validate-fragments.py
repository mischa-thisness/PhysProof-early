#!/usr/bin/env python3
"""Validate the four Lie-theory glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/roots-cartan-simple/validate-fragments.py \
      [--main /path/to/main/checkout] [--siblings /path/to/worktrees/parent]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py,
loaded without executing that generator's top level). The existing catalogue is read from
Git at BASE. A Python port of createGlossaryMatcher (dashboard/src/lib/glossary-tooltips.js)
checks how the reader would route sample phrases; it is a port, not the browser (no JS
runtime works on this host). Claim guards tie specific sentences to the hashed sources.
Nothing outside this directory is written; mutation controls run in memory or in a
temporary directory that is deleted afterwards. Writes validation.json beside this script
and exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
import sys
import tempfile
import unicodedata
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent.parent
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["root-system", "cartan-matrix", "cartan-subalgebra", "simple-lie-algebra"]
# Names in <code> that are Mathlib declarations, not repository declarations.
EXTERNAL_CODE = {"RootPairing", "CartanMatrix.E₈", "IsCartanSubalgebra", "LieAlgebra.IsSimple", "IsSemisimple"}
# Every 'Cartan' in visible prose must sit in one of these phrases (never the bare name).
CARTAN_PHRASES = re.compile(r"Cartan (?:matrix|matrices|subalgebras?|involution|directions|integers)"
                            r"|Killing–Cartan classification")
# Wave-2 sibling ids, from the session-1062 task list (gloss-new-* targets), checked for id clashes.
SIBLING_IDS = {
    "fourier-transform", "l2-function-space", "strong-operator-topology", "mass-shell", "spectrum-condition",
    "poincare-cover", "klein-gordon-equation", "povm", "trace-distance-helstrom", "holevo-quantity",
    "maximally-entangled-state", "perfect-tensor", "cluster-state", "parent-hamiltonian", "topological-group",
    "normal-subgroup-simple-group", "no-small-subgroups", "covering-map", "clifford-algebra", "chiral-spinor",
    "exterior-algebra", "special-orthogonal-group", "quaternions", "octonions", "g2", "haar-measure",
    "jentzsch-theorem", "minlos-theorem", "white-noise"}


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


# --------------------------------------------------------------------------- matcher port

DASHES = "‐‑‒–—―−"


def js_normalize(value: str) -> str:
    value = unicodedata.normalize("NFC", value)
    value = re.sub(f"[{DASHES}]", "-", value)
    value = re.sub(r"\s*-\s*", "-", value)
    return re.sub(r"\s+", " ", value).strip().lower()


def create_matcher(entries: list[dict], code: bool):
    """Port of createGlossaryMatcher(...).find: ambiguous keys get no id; longest term first."""
    terms: dict[str, dict] = {}
    for entry in entries:
        prose = entry["match_terms"] if isinstance(entry.get("match_terms"), list) else [entry["title"]]
        names = [(t, False) for t in prose]
        if code and isinstance(entry.get("code_terms"), list):
            names += [(t, True) for t in entry["code_terms"]]
        for value, exact in names:
            if not isinstance(value, str) or len(value.strip()) < 2 or re.search(r"[$<>]", value):
                continue
            term = unicodedata.normalize("NFC", value).strip()
            key = js_normalize(term)
            previous = terms.get(key)
            if previous and previous["id"] != entry["id"]:
                terms[key] = {"id": None}
            elif not previous:
                terms[key] = {"id": entry["id"], "term": term,
                              "case": exact or bool(re.fullmatch(r"[A-Z][A-Z0-9]+", term))}
    choices = sorted((t for t in terms.values() if t["id"]), key=lambda t: (-len(t["term"]), t["term"]))

    def piece(part: str) -> str:
        if re.fullmatch(r"\s+", part):
            return r"\s+"
        if re.fullmatch(f"[-{DASHES}]", part):
            return rf"\s*[-{DASHES}]\s*"
        return re.escape(part)

    alternatives = ["".join(piece(p) for p in re.split(rf"(\s+|[-{DASHES}])", t["term"]) if p) for t in choices]
    regex = re.compile(r"(?<!\w)(?:" + "|".join(alternatives) + r")(?!\w)", re.I)

    def find(text: str) -> list[str]:
        out = []
        for m in regex.finditer(text):
            t = terms.get(js_normalize(m.group(0)))
            if not t or not t["id"] or (t["case"] and m.group(0) != t["term"]):
                continue
            out.append(t["id"])
        return out
    return find


ROUTING = [  # (phrase, code mode, expected ids in order)
    ("the E8 root system", False, ["e8-root-system"]),
    ("every root system has simple roots", False, ["root-system", "root-system"]),
    ("a semisimple Lie algebra is a sum of simple Lie algebras", False, ["simple-lie-algebra", "simple-lie-algebra"]),
    ("a compact simple Lie group", False, ["compact-simple-lie-group"]),
    ("the Lie algebra of G", False, ["lie-group-algebra"]),
    ("the Cartan subalgebra and the Cartan matrix", False, ["cartan-subalgebra", "cartan-matrix"]),
    ("its Dynkin diagram and its Dynkin index", False, ["cartan-matrix", "anomaly-coefficient"]),
    ("a Cartan involution", False, []),
    ("the actual Cartan splits", False, []),
    ("the Maurer–Cartan equation and Cartan–Dieudonné", False, []),
    ("the Killing form of every Lie ideal", False, ["killing-form", "simple-lie-algebra"]),
    ("RootPairing", True, ["root-system"]),
    ("LieAlgebra.IsSimple ℝ Algebra", True, ["simple-lie-algebra"]),
    ("Cartan.IsCartanSubalgebra", True, ["cartan-subalgebra"]),
    ("CartanMatrix.E₈ i j", True, ["cartan-matrix"]),
    ("rootpairing", True, []),
]


def routing_failures(entries: list[dict]) -> list[dict]:
    prose, code = create_matcher(entries, False), create_matcher(entries, True)
    bad = []
    for phrase, is_code, expected in ROUTING:
        got = (code if is_code else prose)(phrase)
        if got != expected:
            bad.append({"phrase": phrase, "code": is_code, "expected": expected, "got": got})
    return bad


# --------------------------------------------------------------------------- claim guards

def visible_prose(html: str) -> str:
    text = re.sub(r'<p class="entry-references">.*?</p>', "", html, flags=re.S)
    text = re.sub(r"<!--P:.*?<!--/P-->", "", text, flags=re.S)
    text = re.sub(r"<code>.*?</code>", " ", text)
    return re.sub(r"<[^>]+>", " ", text)


def bare_cartan(entries: list[dict]) -> list[dict]:
    found = []
    for e in entries:
        for field in ("match_terms", "code_terms", "aliases"):
            for t in e.get(field, []):
                if js_normalize(t) == "cartan":
                    found.append({"entry": e["id"], "field": field, "term": t})
        prose = visible_prose(e["html"])
        allowed = {m.start() + m.group(0).find("Cartan") for m in CARTAN_PHRASES.finditer(prose)}
        for m in re.finditer(r"Cartan", prose):
            if m.start() not in allowed:
                found.append({"entry": e["id"], "field": "html", "context": prose[max(0, m.start() - 30):m.end() + 30]})
    return found


def claim_guards(read) -> dict:
    """Sentences whose truth is a property of a bound source, checked on that source's bytes."""
    lg = "PhysProof/Algebra/LieGroup/"
    compact = read(lg + "CompactSimple.lean")
    dynkin = re.search(r"^inductive DynkinType\n(.*?)\n\n", compact, re.S | re.M)
    body = re.search(r"^def HasDynkinType\b.*?:=\n(.*?)\n\n", compact, re.S | re.M)
    body = re.sub(r"--[^\n]*", "", body.group(1)) if body else ""
    out = {
        "root-system: E8 modules build no Weyl group": not any(
            re.search(r"weyl", read(lg + f), re.I) for f in ("E8RootSystem.lean", "E8SimpleBase.lean",
                                                              "E8GeckRootIdentification.lean")),
        "root-system: compact_simple_classification is a declared axiom":
            bool(re.search(r"^axiom compact_simple_classification\b", compact, re.M)),
        "root-system: HasDynkinType body uses RootSystem and never mentions G":
            "∃ (Φ : RootSystem" in body and not re.search(r"(?<![\w'])G(?![\w'])", body),
        "cartan-matrix: DynkinType has exactly nine constructors":
            bool(dynkin) and len(re.findall(r"^\s*\|", dynkin.group(1), re.M)) == 9,
        "cartan-subalgebra: Curvature.lean states no IsCartanSubalgebra":
            "IsCartanSubalgebra" not in read("PhysProof/Geometry/FiberBundle/Curvature.lean"),
        "cartan-subalgebra: compact Cartan is a Mathlib IsCartanSubalgebra instance":
            "instance compactCartan_isCartan : compactCartan.IsCartanSubalgebra" in read(lg + "E8GeckCompactCartan.lean"),
        "simple-lie-algebra: SpecialLinearKilling proves no IsSimple and says so":
            "IsSimple" not in read(lg + "SpecialLinearKilling.lean")
            and "simplicity of `sl n K`" in read(lg + "SpecialLinearKilling.lean"),
        "simple-lie-algebra: both E8 simplicity modules carry product_not_simple": all(
            "theorem product_not_simple" in read(lg + f) for f in ("E8GeckSimplicity.lean", "E8GeckCompactSimplicity.lean")),
    }
    return out


def inhouse_rootsystem_unrelated() -> list[str]:
    """'No theorem relates it to the E8 pairing': word-level uses of RootSystem outside Mathlib paths."""
    lines = subprocess.run(["git", "-C", str(WORKTREE), "grep", "-nw", "RootSystem", BASE, "--", "PhysProof"],
                           capture_output=True, text=True).stdout.splitlines()
    lines = [l for l in lines if "Mathlib.LinearAlgebra.RootSystem" not in l and "Mathlib/LinearAlgebra/RootSystem" not in l]
    return [l for l in lines if "PhysProof/Algebra/LieGroup/CompactSimple.lean:" not in l]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    parser.add_argument("--siblings", type=Path, default=None, help="parent of sibling worktrees, read-only")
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

    # 1. Premise: no existing entry (or wave-2 sibling target) already carries these ids.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)) and not (SIBLING_IDS & set(IDS)),
          {"existing": sorted(existing_ids & set(IDS)), "sibling_targets": sorted(SIBLING_IDS & set(IDS))})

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

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})

    # 3a. The sparse worktree lacks other entries' receipts, so repeat the audit in a temporary root that
    #     holds, from Git at BASE, every repository file the catalogue's reviews name, plus this package.
    def referenced(entries: list[dict]) -> set[str]:
        paths = {"dashboard/src/html/glossary-template.html"}
        for e in entries:
            review = e.get("review") if isinstance(e.get("review"), dict) else {}
            receipt = review.get("receipt") if isinstance(review.get("receipt"), dict) else {}
            names = [review.get("source"), receipt.get("path")] + list(review.get("sources") or [])
            names += [s.get("path") for s in review.get("source_snapshots") or [] if isinstance(s, dict)]
            names += list(e.get("source_references") or [])
            paths |= {n for n in names if isinstance(n, str) and n and not n.startswith("https://")}
        return paths

    with tempfile.TemporaryDirectory() as tmp:
        root, copied, absent = Path(tmp), 0, []
        for rel in sorted(referenced(existing)):
            got = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{rel}"], capture_output=True)
            if got.returncode:
                absent.append(rel)
                continue
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_bytes(got.stdout)
            copied += 1
        full_base = cov.audit_entries(copy.deepcopy(existing), root)
        for rel in sorted(referenced(mine) - referenced(existing)):
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_bytes((WORKTREE / rel).read_bytes() if rel.startswith("META/") else git_show(rel))
        full_combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), root)
    check("full-catalogue-audit-base-overlay",
          not full_combined["errors"] and not (set(IDS) & set(full_combined["unreviewed_entries"])),
          {"files_copied_from_base": copied, "named_but_absent_at_base": len(absent),
           "base_errors": len(full_base["errors"]), "combined_errors": full_combined["errors"][:10],
           "base_evidence_bound": full_base["evidence_bound_reviews"],
           "combined_evidence_bound": full_combined["evidence_bound_reviews"],
           "base_match_terms": full_base["match_terms"], "combined_match_terms": full_combined["match_terms"]})

    # 3b. Any subset can be inserted: fragments link only to ids that exist at BASE.
    links = {e["id"]: sorted({h[1:] for h in cov.parse_html(e["html"]).links if h.startswith("#")}) for e in mine}
    check("subset-insertable-links", all(set(v) <= existing_ids for v in links.values()), links)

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
    def lint(html: str, entries: list[dict]) -> list:
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write(html)
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=sem.catalog_terms(entries))
        finally:
            Path(scratch).unlink()

    findings = lint("\n".join(e["html"] for e in mine), existing + mine)
    check("semantic-links", not findings, findings)

    # 8. Every repository declaration named in <code> exists in that entry's BASE sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = [p for p in e["source_references"]]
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
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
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

    # 9. Never the bare word 'Cartan': not as a matching form, and not alone in visible prose.
    bare = bare_cartan(mine)
    check("no-bare-cartan", not bare, bare)

    # 10. Reader routing through the ported matcher, over the whole catalogue plus the fragments.
    routing = routing_failures(existing + mine)
    check("matcher-routing", not routing, {"failures": routing, "phrases": len(ROUTING)})

    # 11. Claim guards on bound sources at BASE, and the tree-wide in-house RootSystem grep.
    guards = claim_guards(lambda p: git_show(p).decode())
    check("claim-guards", all(guards.values()), guards)
    stray = inhouse_rootsystem_unrelated()
    check("inhouse-rootsystem-used-only-in-CompactSimple", not stray, stray)
    if args.main:
        basic = args.main / ".lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean"
        text = basic.read_text() if basic.is_file() else ""
        check("mathlib-pin-proves-E8-det", "theorem E₈_det : (E 8).det = 1" in text,
              {"file": str(basic.relative_to(args.main)), "found": "theorem E₈_det" in text})

    # 12. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": rejected})

    others = lambda skip: [copy.deepcopy(e) for e in mine if e["id"] != skip]

    m = copy.deepcopy(by_id["cartan-matrix"]); m["match_terms"].append("Cartan")
    control("bare-cartan-mutant: add match term 'Cartan' to cartan-matrix", bool(bare_cartan([m])), bare_cartan([m]))

    m = copy.deepcopy(by_id["cartan-matrix"])
    m["html"] = m["html"].replace("Not the Cartan subalgebra,", "Not the Cartan,", 1)
    control("bare-cartan-prose-mutant: 'Not the Cartan subalgebra' -> 'Not the Cartan'", bool(bare_cartan([m])),
            bare_cartan([m]))

    m = copy.deepcopy(by_id["simple-lie-algebra"]); m["match_terms"].append("Lie algebra")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + others("simple-lie-algebra"), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "lie algebra"]
    control("collision-mutant: add 'Lie algebra' to simple-lie-algebra", bool(hit), hit)

    m = copy.deepcopy(by_id["root-system"]); m["match_terms"].append("E8 root system")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + others("root-system"), WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "e8 root system"]
    routed = routing_failures(existing + [m] + others("root-system"))
    control("matching-mutant: root-system also claims 'E8 root system' (audit and matcher must both object)",
            bool(hit) and bool(routed), {"audit": hit, "routing": routed})

    m = copy.deepcopy(by_id["cartan-subalgebra"])
    m["html"] = m["html"].replace("is a nilpotent subalgebra", "is an abelian subalgebra", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: cartan-subalgebra 'nilpotent' -> 'abelian' after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by_id["root-system"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: root-system receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        compact = root / "PhysProof/Algebra/LieGroup/CompactSimple.lean"
        original = compact.read_text()
        compact.write_text(original.replace("axiom compact_simple_classification",
                                            "theorem compact_simple_classification", 1))
        r = cov.review_freshness(e, root)
        guard = claim_guards(lambda p: (root / p).read_text() if (root / p).is_file() else git_show(p).decode())
        control("axiom-discharge-mutant: compact_simple_classification becomes a theorem; review stale and guard fails",
                bool(r["stale"]) and not guard["root-system: compact_simple_classification is a declared axiom"],
                {"stale": r["stale"], "guard": guard["root-system: compact_simple_classification is a declared axiom"]})
        compact.write_text(original)
        rs = root / "PhysProof/Algebra/LieGroup/E8RootSystem.lean"
        rs.write_text(rs.read_text() + "\n/-- mutant -/\ndef weylGroupMutant : Nat := 0\n")
        r = cov.review_freshness(e, root)
        guard = claim_guards(lambda p: (root / p).read_text() if (root / p).is_file() else git_show(p).decode())
        control("weyl-mutant: a Weyl-group declaration appears in E8RootSystem.lean; review stale and guard fails",
                bool(r["stale"]) and not guard["root-system: E8 modules build no Weyl group"],
                {"stale": r["stale"], "guard": guard["root-system: E8 modules build no Weyl group"]})

    m = copy.deepcopy(by_id["root-system"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("CompactSimple.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop CompactSimple.lean from the root-system snapshots", bool(r), r)

    m = copy.deepcopy(by_id["simple-lie-algebra"])
    m["html"] = m["html"].replace('<a href="#compact-simple-lie-group">compact simple Lie group</a>',
                                  '<a href="#compact-simple-lie-group">simple Lie algebra</a>', 1)
    f = lint(m["html"], existing + mine)
    control("semantic-mutant: link text 'simple Lie algebra' pointed at #compact-simple-lie-group", bool(f), f)

    m = copy.deepcopy(by_id["root-system"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one root-system scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by_id["cartan-matrix"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the cartan-matrix entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(by_id["cartan-subalgebra"])
    m["html"] = m["html"].replace("gellMann_cartan_maximality", "gellMann_cartan_minimality", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent gellMann_cartan_minimality in cartan-subalgebra", bool(r), r)

    m = copy.deepcopy(by_id["cartan-matrix"])
    m["html"] = m["html"].replace('<a href="#determinant">determinant</a>',
                                  '<a href="#determinant">determinant</a> · <a href="#root-system">root system</a>', 1)
    links_m = {h[1:] for h in cov.parse_html(m["html"]).links if h.startswith("#")}
    control("subset-mutant: cartan-matrix links to sibling fragment #root-system", not links_m <= existing_ids,
            sorted(links_m - existing_ids))

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 13. Read-only sibling scan: proposed wave-2 fragments that already exist on disk.
    if args.siblings:
        rows = []
        mine_keys = {cov.normalize_term(t): e["id"] for e in mine for t in e["match_terms"] + e.get("code_terms", [])}
        for path in sorted(args.siblings.glob("claude-gloss-new-*/META/glossary-new-concepts-2026-11-16/*/entries/*.json")):
            if HERE in path.parents:
                continue
            try:
                other = json.loads(path.read_text())
            except ValueError:
                continue
            clash = sorted({t for t in other.get("match_terms", []) + other.get("code_terms", [])
                            if cov.normalize_term(t) in mine_keys})
            rows.append({"path": str(path.relative_to(args.siblings)), "id": other.get("id"),
                         "id_clash": other.get("id") in IDS, "term_clash": clash})
        report["sibling_scan"] = rows
        check("sibling-fragments-no-clash", not any(r["id_clash"] or r["term_clash"] for r in rows),
              {"fragments_seen": len(rows), "clashes": [r for r in rows if r["id_clash"] or r["term_clash"]]})

    # 14. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f"{sum(c['rejected'] for c in controls)}/{len(controls)}",
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

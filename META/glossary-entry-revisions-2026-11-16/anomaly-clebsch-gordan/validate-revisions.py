#!/usr/bin/env python3
"""Validate the five replacement glossary entries against the base catalogue, read-only.

The first four correct sentences that called proved results axioms; the fifth
(symmetric-exterior-power) renews a stale review and adds one SU(4) exterior-square paragraph.

Run from the worktree root:
  python3 META/glossary-entry-revisions-2026-11-16/anomaly-clebsch-gordan/validate-revisions.py \
      [--main /path/to/main/checkout]

Uses the repository's own checkers (scripts/check-glossary-coverage.py,
scripts/check-glossary-semantic.py and the popup extractor of scripts/build-glossary.py,
loaded without executing that generator's top level). The catalogue and every source are
read from Git at BASE. With --main, the whole replaced catalogue is also audited in a
temporary copy of exactly the files the catalogue references (taken from the main checkout,
plus this package), so every other entry keeps its real receipt. Nothing outside this
directory is written; mutation controls run in temporary directories deleted afterwards.
Writes validation.json beside this script and exits nonzero on any failure.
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
from collections import Counter
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-entry-revisions-2026-11-16/anomaly-clebsch-gordan"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
CORE = ["anomaly", "anomaly-cancellation", "su2-irrep", "lie-group-algebra"]
SEP = "symmetric-exterior-power"
IDS = CORE + [SEP]
EXT_KERNEL = "PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareKernel.lean"
EXT_ACTION = "PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareAction.lean"
ENTRY_PATH = "dashboard/src/data/glossary-entries.json"
ANOMALY = "PhysProof/Physics/GUT/AnomalyCancellation.lean"
SU2IRREPS = "PhysProof/Algebra/LieGroup/SU2Irreps.lean"
SMGROUP = "PhysProof/Physics/GUT/StandardModelGroup.lean"
LIE = "PhysProof/Algebra/LieGroup/"
SU2_CHAIN = [SU2IRREPS] + [LIE + f"SU2Polynomial{s}.lean" for s in
                           ("Representation", "Irreducibility", "Unitarity", "TensorIntertwiners",
                            "ClebschGordan", "UnitaryClebschGordan")]
# Phrases the revision removes because the base-revision sources contradict them.
CONTRADICTED = ["opaque proposition supplied by a named axiom", "is an opaque axiom",
                "opaque type, with inhabitation supplied by an axiom", "still relies on a declared axiom",
                "does not yet state or construct"]
LIE_TOKENS = r"\bLieAlgebra\b|\bLieRing\b|\bLieModule\b|\bLieHom\b|→ₗ⁅|⁅"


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


_cache: dict[str, bytes] = {}


def git_show(path: str) -> bytes:
    if path not in _cache:
        _cache[path] = subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                                      capture_output=True).stdout
    return _cache[path]


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


# ----------------------------------------------------------------------------- premise instruments

def premise_facts(texts: dict[str, str]) -> dict:
    """The facts the revision rests on, read from source text (not from glossary prose)."""
    a, s = texts[ANOMALY], texts[SU2IRREPS]
    return {
        "anomaly_axiom_lines": len(re.findall(r"^axiom\b", a, re.M)),
        "su2irreps_axiom_lines": len(re.findall(r"^axiom\b", s, re.M)),
        "spin10_prop_is_def": bool(re.search(r"^def Spin10SpinorAnomalyFreeHolds : Prop :=", a, re.M)),
        "spin10_theorem": bool(re.search(r"^theorem anomaly_cancels_spin10_spinor : Spin10SpinorAnomalyFreeHolds",
                                         a, re.M)),
        "spin10_placeholder_is_theorem": bool(re.search(
            r"^theorem Spin10SpinorAnomalyFreeHolds\.placeholder : Spin10SpinorAnomalyFreeHolds", a, re.M)),
        "spin10_guards": all(f"assert_pure_kernel {n}" in a for n in
                             ("Spin10SpinorAnomalyFreeHolds", "anomaly_cancels_spin10_spinor",
                              "Spin10SpinorAnomalyFreeHolds.placeholder", "spin10_anomaly_quadratic_control")),
        "cg_iso_is_structure": bool(re.search(r"^structure ClebschGordanEquivariantIso \(j1 j2 : SpinLabel\) : Type where",
                                              s, re.M)),
        "cg_inhabited_is_theorem": bool(re.search(r"^theorem clebschGordan_equivariant_iso_inhabited_axiom ", s, re.M)),
        "cg_guards": all(f"assert_pure_kernel {n}" in s for n in
                         ("ClebschGordanEquivariantIso", "clebschGordan_equivariant_iso_inhabited_axiom",
                          "clebschGordanDecomp_unconditional")),
        "no_opaque_decl": not re.search(r"^\s*opaque\b", a + "\n" + s, re.M),
    }


def lie_free(texts: dict[str, str]) -> dict[str, list[str]]:
    """Lie-algebra tokens in code (comments and docstrings stripped) of the SU(2) chain."""
    hits = {}
    for path in SU2_CHAIN:
        code = re.sub(r"/-.*?-/", "", texts[path], flags=re.S)
        code = re.sub(r"--[^\n]*", "", code)
        found = sorted(set(re.findall(LIE_TOKENS, code)))
        if found:
            hits[path] = found
    return hits


IRREDUCIBLE = r"(?<!RootSystem\.)(?<!Φ\.)\bIsIrreducible\b"
SU2_NAME = r"\bSU2\b|SpecialUnitaryGroup 2|specialUnitaryGroup \(Fin 2\)"


def su2_classification_files(tree: list[str], override: dict[str, str] | None = None) -> list[str]:
    """Lean files at BASE that use representation irreducibility and also name SU(2).

    Root-system irreducibility (RootSystem.IsIrreducible, Phi.IsIrreducible) is excluded: the first run
    flagged CompactSimple.lean, which uses only that notion and SU(2) non-commutativity (inspected)."""
    out = []
    for path in tree:
        if not path.endswith(".lean"):
            continue
        text = (override or {}).get(path) or git_show(path).decode(errors="replace")
        if re.search(IRREDUCIBLE, text) and re.search(SU2_NAME, text):
            out.append(path)
    return sorted(out)


def sep_kernel_statement(texts: dict[str, str]) -> dict:
    k, a = texts[EXT_KERNEL], texts[EXT_ACTION]
    return {
        "kernel_iff": bool(re.search(r"^theorem exteriorSquareAction_eq_one_iff \(U : SU4\) :\n\s+exteriorSquareAction U = 1 "
                                     r"↔ U = 1 ∨ U = negativeIdentity :=", k, re.M)),
        "negative_identity_is_minus_I": "def negativeIdentity : SU4 := ⟨Matrix.diagonal ![-1, -1, -1, -1]" in a,
        "action_into_SO6": "def exteriorSquareAction : SU4 →* SpecialOrthogonalGroup 6 where" in a,
        "compound_is_minors": bool(re.search(r"A \(lowerIndex i\) \(lowerIndex j\) \* A \(upperIndex i\) \(upperIndex j\) -",
                                             a)),
        "kernel_guarded": "assert_pure_kernel exteriorSquareAction_eq_one_iff" in k,
    }


def hypercharge_sums(text: str) -> dict:
    """Parse hypercharge, colorDim and weakIsospinDim and compute the unsigned and chirality-signed sums."""
    def table(name: str) -> dict[str, Fraction]:
        body = re.search(rf"^def {name} : SMFieldType → \S+\n((?:  \| \.\w+ +=> [^\n]+\n)+)", text, re.M).group(1)
        return {k: Fraction(v.strip().replace(" ", "")) for k, v in re.findall(r"\| \.(\w+) +=> ([^\n]+)", body)}
    y, c, w = table("hypercharge"), table("colorDim"), table("weakIsospinDim")
    unsigned = sum(c[f] * w[f] * y[f] for f in y)
    left = [f for f in y if f.endswith("L")]
    signed = sum(c[f] * w[f] * y[f] * (1 if f in left else -1) for f in y)
    return {"hypercharge": {k: str(v) for k, v in y.items()}, "unsigned_sum": str(unsigned),
            "left_minus_right_sum": str(signed), "left_handed": left}


def su5_coefficients(text: str) -> dict:
    anti = int(re.search(r"^def anomaly_antifundamental : AnomalyCoefficient := ⟨(-?\d+)⟩", text, re.M).group(1))
    m = re.search(r"^def anomaly_antisymmetric \(N : ℕ\) : AnomalyCoefficient := ⟨\(N : ℤ\) - (\d+)⟩", text, re.M)
    shift = int(m.group(1))
    return {"antifundamental": anti, "antisymmetric_shift": shift, "sum_at_5": anti + (5 - shift)}


# ----------------------------------------------------------------------------- main

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for whole-catalogue audit")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show(ENTRY_PATH))
    by_id = {e["id"]: e for e in existing}
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    changes = json.loads((HERE / "changes.json").read_text())
    replaced = [next((m for m in mine if m["id"] == e["id"]), e) for e in existing]
    tree = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", BASE, "PhysProof"],
                          check=True, capture_output=True, text=True).stdout.split()
    texts = {p: git_show(p).decode() for p in {ANOMALY, SU2IRREPS, SMGROUP, EXT_KERNEL, EXT_ACTION, *SU2_CHAIN}}
    report: dict = {"base": BASE, "existing_entries": len(existing), "revised_entries": IDS, "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: the base-revision sources contradict the old sentences.
    facts = premise_facts(texts)
    counts_zero = all(v == 0 for k, v in facts.items() if k.endswith("_axiom_lines"))
    flags_true = all(v is True for k, v in facts.items() if not k.endswith("_axiom_lines"))
    check("premise-source-facts", counts_zero and flags_true, facts)
    old_hits = {i: [p for p in CONTRADICTED if p in by_id[i]["html"]] for i in CORE}
    check("premise-old-text-contradicted", all(old_hits.values()), old_hits)
    new_hits = {m["id"]: [p for p in CONTRADICTED + ["opaque"] if p in m["html"]] for m in mine}
    check("no-contradicted-phrase-remains", not any(new_hits.values()), new_hits)

    # 2. Exactly the recorded spans changed; identity fields and matching vocabulary untouched.
    span_problems = []
    for m in mine:
        old = by_id[m["id"]]
        html = old["html"]
        for span in changes["entries"][m["id"]]["changes"]:
            if html.count(span["old"]) != 1:
                span_problems.append({"entry": m["id"], "old_occurrences": html.count(span["old"])})
            html = html.replace(span["old"], span["new"], 1)
        if html != m["html"]:
            span_problems.append({"entry": m["id"], "problem": "recorded spans do not reproduce the new html"})
        for key in ("id", "title", "category", "aliases", "match_terms", "code_terms"):
            if old.get(key) != m.get(key):
                span_problems.append({"entry": m["id"], "changed_identity_field": key})
        dropped = [p for p in old.get("source_references", []) if p not in m["source_references"]]
        if dropped:
            span_problems.append({"entry": m["id"], "dropped_source_references": dropped})
    check("only-recorded-spans-changed", not span_problems, span_problems)

    # 3. Structural audit with the repository checker in this (sparse) worktree: no new errors.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(replaced), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    mine_errors = [e for e in combined["errors"] if e.get("term") in IDS]
    check("audit-entries-introduced-errors", not introduced and not mine_errors,
          {"introduced": [list(k) for k in introduced], "errors_on_revised_entries": mine_errors,
           "baseline_errors_environment_only": sum(error_keys(baseline).values())})
    bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("revised-entries-evidence-bound", bound == IDS, {"bound": bound})

    # 4. Version-2 binding of each entry to its receipt and sources.
    fresh = {e["id"]: cov.review_freshness(e, WORKTREE) for e in mine}
    check("review-freshness", all(r["bound"] and not r["errors"] and not r["stale"] for r in fresh.values()), fresh)
    receipts = {}
    for e in mine:
        record = json.loads((WORKTREE / e["review"]["receipt"]["path"]).read_text())
        receipts[e["id"]] = record["evidence"]["disposition"]
    check("receipt-disposition", all(d == "corrected-and-source-reviewed" for d in receipts.values()), receipts)

    # 5. Snapshot hashes equal the BASE blobs (and the main checkout's files when given).
    drift = []
    for e in mine:
        for snap in e["review"]["source_snapshots"]:
            row = {"path": snap["path"], "recorded": snap["sha256"],
                   "base": hashlib.sha256(git_show(snap["path"])).hexdigest(),
                   "worktree": hashlib.sha256((WORKTREE / snap["path"]).read_bytes()).hexdigest()}
            if args.main:
                row["main_worktree"] = hashlib.sha256((args.main / snap["path"]).read_bytes()).hexdigest()
            if len({v for k, v in row.items() if k != "path"}) != 1:
                drift.append(row)
    check("snapshots-equal-base", not drift, drift)

    # 6. Popup definition extraction and length within the base catalogue's range.
    popups = {e["id"]: {"old": len(definition_text(by_id[e["id"]]["html"])), "new": len(definition_text(e["html"]))}
              for e in mine}
    base_lengths = sorted(len(definition_text(e["html"])) for e in existing)
    base_max = base_lengths[-1]
    check("popup-length-within-base-range", all(200 < p["new"] <= base_max for p in popups.values()),
          {"base_max": base_max, "base_median": base_lengths[len(base_lengths) // 2],
           "base_p99": base_lengths[int(0.99 * len(base_lengths))], "entries": popups})

    # 7. Semantic link lint over the revised html.
    catalog = sem.catalog_terms(replaced)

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

    # 8. Every declaration named in <code> exists in that entry's BASE local sources.
    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = [s["path"] for s in e["review"]["source_snapshots"]]
            corpus = "\n".join(git_show(p).decode() for p in local)
            for name in re.findall(r"<code>([^<]+)</code>", e["html"]):
                if name.startswith("PhysProof/") or name.endswith(".lean"):
                    continue
                # A span starting with '_' quotes a name suffix (for example '_axiom').
                before = r"\w" if name.startswith("_") else r"(?<![\w'.])"
                if not re.search(before + re.escape(name) + r"(?![\w'])", corpus):
                    missing.append({"entry": e["id"], "name": name})
        return missing

    unresolved = unresolved_names(mine)
    check("code-names-resolve", not unresolved,
          {"unresolved": unresolved,
           "code_spans_checked": sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) for e in mine)})

    # 8b. Reference-line file leaves name bound snapshots (a listed file that is not hashed would not
    #     make the review stale when it changes).
    def unbound_reference_files(entries: list[dict]) -> list[dict]:
        out = []
        for e in entries:
            refs = re.search(r'<p(?: class="entry-references")?>((?:Source review:|<a [^>]*>Source:).*?)</p>',
                             e["html"], flags=re.S).group(1)
            bound = [s["path"] for s in e["review"]["source_snapshots"]]
            for name in re.findall(r"<code>([^<]+\.lean)</code>", refs):
                pattern = re.escape(name).replace(r"\*", "[^/]*")
                if not any(re.search(r"(^|/)" + pattern + r"$", p) for p in bound):
                    out.append({"entry": e["id"], "reference": name})
        return out

    unbound_refs = unbound_reference_files(mine)
    check("reference-files-bound", not unbound_refs, unbound_refs)

    # 8c. CamelCase module-family mentions in prose must be bound to a hashed source of that family.
    stems = {part.removesuffix(".lean") for path in tree for part in path.split("/")[1:]}
    stems = {t for t in stems if len(t) >= 8 and t[0].isupper()} - {"PhysProof"}

    def unbound_mentions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r'<p class="entry-references">.*?</p>', "", e["html"], flags=re.S)
            prose = re.sub(r"<[^>]+>", " ", prose)
            bound = [s["path"] for s in e["review"]["source_snapshots"]]
            for word in sorted(set(re.findall(r"[A-Za-z][A-Za-z0-9]+", prose))):
                camel = len(word) >= 8 and sum(ch.isupper() for ch in word) >= 2
                if camel and any(t.startswith(word) for t in stems) and not any(word in p for p in bound):
                    found.append({"entry": e["id"], "mention": word})
        return found

    unbound = unbound_mentions(mine)
    check("prose-module-mentions-bound", not unbound, unbound)

    # 9. Content claims the new prose makes, re-measured from the BASE sources.
    lie_hits = lie_free(texts)
    check("lie-group-algebra: SU(2) chain builds no Lie-algebra object", not lie_hits,
          {"files": SU2_CHAIN, "tokens": LIE_TOKENS, "hits": lie_hits})
    classification = su2_classification_files(tree)
    allowed = set(SU2_CHAIN)
    check("su2-irrep: IsIrreducible with SU(2) only in the polynomial chain", set(classification) <= allowed,
          {"files": classification})
    hyper = hypercharge_sums(texts[SMGROUP])
    check("anomaly-cancellation: hypercharge sums (unsigned as proved; signed also zero)",
          hyper["unsigned_sum"] == "0" and hyper["left_minus_right_sum"] == "0", hyper)
    su5 = su5_coefficients(texts[ANOMALY])
    check("anomaly: SU(5) recorded coefficients -1 and N-4 cancel at N=5",
          su5 == {"antifundamental": -1, "antisymmetric_shift": 4, "sum_at_5": 0}, su5)

    kernel = sep_kernel_statement(texts)
    check("symmetric-exterior-power: kernel statement is exactly {1, -I} and the map lands in SO(6)",
          all(kernel.values()), kernel)
    sep = next(m for m in mine if m["id"] == SEP)
    links = re.findall(r'https://git\.sr\.ht/~thisness-us/PhysProof-alpha/tree/([0-9a-f]{40})/', sep["html"])
    remote = subprocess.run(["git", "-C", str(WORKTREE), "branch", "-r", "--contains", BASE],
                            capture_output=True, text=True).stdout.split()
    check("symmetric-exterior-power: source permalink names the reviewed revision (local sourcehut ref)",
          links == [BASE] and "sourcehut/main" in remote,
          {"permalink_revisions": links, "remote_branches_containing_base": remote,
           "note": "remote-tracking refs as of the last fetch; the URL was not fetched"})

    # 10. Whole-catalogue audit with every other entry's real receipt (copy of referenced files only).
    def build_root(dest: Path, src: Path, entries: list[dict]) -> None:
        paths = {"dashboard/src/html/glossary-template.html"}
        for e in entries:
            r = e.get("review") or {}
            for p in [r.get("source")] + list(r.get("sources") or []) + list(e.get("source_references") or []):
                if isinstance(p, str) and not p.startswith("https://"):
                    paths.add(p)
            if isinstance(r.get("receipt"), dict):
                paths.add(r["receipt"]["path"])
            for s in r.get("source_snapshots") or []:
                paths.add(s["path"])
        for p in paths:
            origin = src / p
            if origin.is_file():
                (dest / p).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(origin, dest / p)
            elif origin.is_dir():
                (dest / p).mkdir(parents=True, exist_ok=True)

    if args.main:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            build_root(root, args.main, existing)
            base_full = cov.audit_entries(copy.deepcopy(existing), root)
            for e in mine:
                for rel in [e["review"]["receipt"]["path"]] + [s["path"] for s in e["review"]["source_snapshots"]]:
                    (root / rel).parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(WORKTREE / rel, root / rel)
            new_full = cov.audit_entries(copy.deepcopy(replaced), root)
        intro = error_keys(new_full) - error_keys(base_full)
        check("whole-catalogue-audit (main receipts)",
              not intro and not base_full["errors"] and set(IDS) <= set(base_full["stale_reviews"])
              and not set(IDS) & set(new_full["stale_reviews"])
              and len(new_full["stale_reviews"]) == len(base_full["stale_reviews"]) - len(IDS),
              {"errors_base": len(base_full["errors"]), "errors_revised": len(new_full["errors"]),
               "introduced": [list(k) for k in intro],
               "stale_reviews_base": len(base_full["stale_reviews"]),
               "stale_reviews_revised": len(new_full["stale_reviews"]),
               "evidence_bound_base": base_full["evidence_bound_reviews"],
               "evidence_bound_revised": new_full["evidence_bound_reviews"],
               "targets_stale_at_base": sorted(set(IDS) & set(base_full["stale_reviews"]))})

    # 11. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    m = copy.deepcopy(mine[0])
    m["html"] = m["html"].replace("now labels a theorem, not an axiom", "is supplied by a named axiom", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("regression-mutant: anomaly text says the name is 'supplied by a named axiom' after review",
            r["stale"] and any(p in m["html"] for p in CONTRADICTED + ["supplied by a named axiom"]), r["stale"])

    m = copy.deepcopy(mine[2])
    m["html"] = m["html"].replace("is a structure", "is an opaque type, with inhabitation supplied by an axiom", 1)
    hits = [p for p in CONTRADICTED + ["opaque"] if p in m["html"]]
    control("contradicted-phrase-mutant: reinsert the old su2-irrep wording", bool(hits), hits)

    m = copy.deepcopy(mine[3]); m["match_terms"] = m["match_terms"] + ["Lie theory"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add 'Lie theory' to lie-group-algebra after review", bool(r["stale"]), r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = mine[0]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        original = (root / ANOMALY).read_text()
        axiom_back = original.replace(
            "theorem Spin10SpinorAnomalyFreeHolds.placeholder : Spin10SpinorAnomalyFreeHolds :=\n  anomaly_cancels_spin10_spinor",
            "axiom Spin10SpinorAnomalyFreeHolds.placeholder : Spin10SpinorAnomalyFreeHolds", 1)
        (root / ANOMALY).write_text(axiom_back)
        r = cov.review_freshness(e, root)
        mutant_facts = premise_facts({**texts, ANOMALY: axiom_back})
        control("axiom-reintroduction-mutant: make .placeholder an axiom again (clean copy first); premise and "
                "review must both fail",
                axiom_back != original and clean["bound"] and not clean["errors"] and not clean["stale"]
                and r["stale"] and mutant_facts["anomaly_axiom_lines"] == 1
                and not mutant_facts["spin10_placeholder_is_theorem"],
                {"clean_copy": clean, "mutant_stale": r["stale"], "mutant_facts": mutant_facts})
        (root / ANOMALY).write_text(original)
        tampered = (root / receipt_path).read_text().replace("corrected-and-source-reviewed", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: anomaly receipt disposition edited after hashing", bool(r["errors"]),
                r["errors"])
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        lie = root / "PhysProof/Algebra/LieGroup/EuclideanSpin10LieAction.lean"
        lie.write_bytes(lie.read_bytes() + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to EuclideanSpin10LieAction.lean", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(mine[0])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"]
                                       if not s["path"].endswith("EuclideanSpin10LieAction.lean")]
    r = cov.review_freshness(m, WORKTREE)
    control("snapshot-drop-mutant: drop EuclideanSpin10LieAction.lean from anomaly snapshots", bool(r["errors"]),
            r["errors"])
    r = unbound_reference_files([m])
    control("reference-unbound-mutant: same drop, reference line still names the file", bool(r), r)

    m = copy.deepcopy(mine[2])
    m["html"] = m["html"].replace("clebschGordan_equivariant_iso_inhabited_axiom",
                                  "clebschGordan_equivariant_iso_inhabited", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent clebschGordan_equivariant_iso_inhabited", bool(r), r)

    r = lie_free({**texts, SU2_CHAIN[5]: texts[SU2_CHAIN[5]] +
                  "\ndef su2Bracket : LieAlgebra.Orthogonal.so (Fin 3) ℝ →ₗ⁅ℝ⁆ Module.End ℂ (Vec 1) := sorry\n"})
    control("lie-token-mutant: add an su(2)-style Lie hom to SU2PolynomialClebschGordan.lean", bool(r), r)
    r = lie_free({**texts, SU2_CHAIN[0]: texts[SU2_CHAIN[0]] + "\n/-- uses a LieAlgebra only in prose -/\n"})
    control("lie-token-docstring-control: a LieAlgebra mention inside a docstring is not code (must pass)",
            bool(r), r)
    controls[-1]["expected"] = "accepted"

    compact = "PhysProof/Algebra/LieGroup/CompactSimple.lean"
    r = su2_classification_files(tree, {compact: git_show(compact).decode() +
        "\ntheorem su2_irrep_classified (V : Type) [AddCommGroup V] [Module ℂ V] "
        "(ρ : Representation ℂ SU2 V) (h : ρ.IsIrreducible) : True := trivial\n"})
    control("classification-mutant: an SU(2) irreducibility theorem outside the polynomial chain",
            not set(r) <= set(SU2_CHAIN), r)

    mutant_k = texts[EXT_KERNEL].replace("exteriorSquareAction U = 1 ↔ U = 1 ∨ U = negativeIdentity :=",
                                         "exteriorSquareAction U = 1 ↔ U = 1 :=", 1)
    r = sep_kernel_statement({**texts, EXT_KERNEL: mutant_k})
    control("kernel-mutant: kernel statement weakened to {1}", not all(r.values()), r)

    mutant_sm = texts[SMGROUP].replace("  | .electronR      => -1\n", "  | .electronR      => 1\n", 1)
    h = hypercharge_sums(mutant_sm)
    control("hypercharge-mutant: electronR hypercharge +1 instead of -1", h["unsigned_sum"] != "0", h)
    mutant_an = texts[ANOMALY].replace("⟨(N : ℤ) - 4⟩", "⟨(N : ℤ) - 3⟩", 1)
    s5 = su5_coefficients(mutant_an)
    control("su5-coefficient-mutant: antisymmetric coefficient N-3", s5["sum_at_5"] != 0, s5)

    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#anomaly-coefficient">anomaly cancellation</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'anomaly cancellation' linked to #anomaly-coefficient", bool(f), f)

    m = copy.deepcopy(mine[1])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: triple the anomaly-cancellation scope paragraph", grown > base_max,
            {"chars": grown, "base_max": base_max})

    report["controls"] = controls
    check("mutation-controls", all(c["rejected"] for c in controls if c["expected"] == "rejected")
          and all(not c["rejected"] for c in controls if c["expected"] == "accepted"),
          [c["name"] for c in controls if (c["expected"] == "rejected") != c["rejected"]])

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"], c["expected"], c["rejected"]) for c in controls]},
                     indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

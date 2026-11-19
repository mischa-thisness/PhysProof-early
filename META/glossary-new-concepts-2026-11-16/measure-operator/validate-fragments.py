#!/usr/bin/env python3
"""Validate the four measure/operator glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/measure-operator/validate-fragments.py \
      [--main /path/to/main/checkout] [--siblings /path/to/worktrees/dir]

Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py. Uses the
repository's own checkers (scripts/check-glossary-coverage.py, scripts/check-glossary-semantic.py
and the popup extractor of scripts/build-glossary.py, loaded without executing that generator's
top level). The existing catalogue and all Lean sources are read from Git at BASE. Nothing
outside this directory is written; mutation controls run in a temporary directory that is
deleted afterwards. Writes validation.json beside this script and exits nonzero on any failure.

New relative to the precedent:
  * check 12 re-derives, from the BASE tree, the four tree-wide claims the entries make
    (nuclear instances, positivity-improving operators, users of the uniform-gap theorem,
    absence of a coordinate-independence theorem for discrete white noise). Hash binding
    cannot cover a claim about files that do not yet exist; rerunning this check on a newer
    revision (--rev) is the renewal test for those sentences;
  * check 13 compares ids and matching vocabulary with the sibling wave-2 glossary packages
    found on disk (advisory inputs: those branches are not integrated and may change).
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
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
OUT_REL = "META/glossary-new-concepts-2026-11-16/measure-operator"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["haar-measure", "jentzsch-theorem", "minlos-theorem", "white-noise"]
# Names in <code> that are Mathlib declarations or file/module names, not repository declarations.
EXTERNAL_CODE = {"haarMeasure", "Measure.haar", "WeakDual ℝ E"}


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


def git_show(path: str, rev: str = BASE) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{rev}:{path}"], check=True,
                          capture_output=True).stdout


def lean_tree(rev: str = BASE) -> dict[str, str]:
    """All PhysProof/**/*.lean files at a revision, read from Git (works in the sparse worktree)."""
    names = subprocess.run(["git", "-C", str(WORKTREE), "ls-tree", "-r", "--name-only", rev, "PhysProof"],
                           check=True, capture_output=True, text=True).stdout.split()
    names = [n for n in names if n.endswith(".lean")]
    out = subprocess.run(["git", "-C", str(WORKTREE), "cat-file", "--batch"], check=True, capture_output=True,
                         input="".join(f"{rev}:{n}\n" for n in names).encode()).stdout
    files, pos = {}, 0
    for name in names:
        header_end = out.index(b"\n", pos)
        size = int(out[pos:header_end].split()[2])
        files[name] = out[header_end + 1: header_end + 1 + size].decode("utf-8", "replace")
        pos = header_end + 1 + size + 1
    return files


def strip_comments(text: str) -> str:
    text = re.sub(r"/-.*?-/", " ", text, flags=re.S)
    return re.sub(r"--[^\n]*", " ", text)


def tree_claims(files: dict[str, str]) -> dict:
    """The tree-wide claims made on the pages, recomputed from source text (comments removed)."""
    code = {p: strip_comments(t) for p, t in files.items()}
    nuclear = sorted({m.group(1).strip() for t in code.values()
                      for m in re.finditer(r"(?:theorem|instance)[^:\n]*:\s*IsHilbertNuclear\s+([^\s:=]+)", t)})
    analysis = ("PhysProof/Analysis/PerronFrobenius.lean", "PhysProof/Analysis/JentzschSimplicity.lean")
    pi_files = sorted(p for p, t in code.items() if p not in analysis and re.search(r"\bIsPositivityImproving\b", t))
    uniform_users = sorted(p for p, t in code.items() if p != analysis[1]
                           and "jentzsch_uniformGap_of_positivityImproving" in t)
    white = [p for p, t in code.items() if "/Measure/RapidDecrease" in p or p.endswith("/GaussianCylindrical.lean")
             or re.search(r"\b(?:ell2Cov|whiteNoise_exists|RapidDecrease)\b", t)]
    # Probabilistic independence only: Mathlib's predicates, as whole tokens. (The first draft matched
    # names containing 'Indep' and flagged linearIndependent_unitSeq, which is linear independence.)
    indep = sorted(f"{p}:{m.group(0)}" for p in white
                   for m in re.finditer(r"\b(?:iIndepFun|IndepFun|iIndep|Indep|iIndepSet|IndepSet)\b", code[p]))
    return {"isHilbertNuclear_carriers": nuclear, "files_mentioning_IsPositivityImproving_outside_analysis": pi_files,
            "users_of_jentzsch_uniformGap": uniform_users, "white_noise_independence_theorems": indep}


EXPECTED_CLAIMS = {
    "isHilbertNuclear_carriers": ["RapidDecrease", "ℝ"],
    "files_mentioning_IsPositivityImproving_outside_analysis": [
        "PhysProof/Physics/QFT/Constructive/WilsonTransferL2Real.lean"],
    "users_of_jentzsch_uniformGap": [],
    "white_noise_independence_theorems": [],
}


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for corpus/drift")
    parser.add_argument("--siblings", type=Path, default=None,
                        help="directory holding sibling worktrees (read-only) for the wave-2 collision check")
    parser.add_argument("--rev", default=BASE, help="revision for the tree-wide claim check (default BASE)")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    by = {e["id"]: e for e in mine}
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: no existing entry already carries these ids.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)), sorted(existing_ids & set(IDS)))

    # 2. Collision of automatic matching vocabulary (prose and code), normalized as the checker does,
    #    plus the browser's dash folding (U+2010-2015, U+2212 -> '-').
    def fold(t: str) -> str:
        return cov.normalize_term(re.sub(r"[‐-―−]", "-", t))

    owner: dict[str, set[str]] = {}
    for e in existing:
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(fold(t), set()).add(e["id"])
    collisions, internal = [], Counter()
    for e in mine:
        for t in set(fold(x) for x in e["match_terms"] + e.get("code_terms", [])):
            internal[t] += 1
            if t in owner:
                collisions.append({"entry": e["id"], "term": t, "existing_owner": sorted(owner[t])})
    dup = [k for k, n in internal.items() if n > 1]
    check("match-term-collisions", not collisions and not dup,
          {"collisions": collisions, "duplicates_across_new_entries": dup, "terms_checked": sum(internal.values())})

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

    # 7b. Internal anchors point only at ids that exist at BASE, so each fragment inserts alone.
    anchors = {e["id"]: sorted(set(re.findall(r'href="#([^"]+)"', e["html"]))) for e in mine}
    dangling = {i: [a for a in a_list if a not in existing_ids] for i, a_list in anchors.items()}
    check("anchors-exist-at-base", not any(dangling.values()), {"anchors": anchors, "dangling": dangling})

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

    # 8b. A sentence about a repository module family must be bound to a hashed source of that family
    #     (precedent rule: CamelCase word of >= 8 characters with >= 2 capitals that begins a module or
    #     directory name at BASE).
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

    # 12. Tree-wide claims (not coverable by hash binding) recomputed from the tree at --rev.
    files = lean_tree(args.rev)
    claims = tree_claims(files)
    check("tree-wide-claims-hold", claims == EXPECTED_CLAIMS,
          {"rev": args.rev, "lean_files_scanned": len(files), "observed": claims, "expected": EXPECTED_CLAIMS})

    # 13. Sibling wave-2 glossary packages (advisory inputs read from disk, not from Git).
    if args.siblings:
        sib_files = sorted(p for p in args.siblings.glob("claude-gloss-*-2026-11-16/META/glossary-*-2026-11-16/*/entries/*.json")
                           if "claude-gloss-new-measure-operator-2026-11-16" not in str(p))
        sib_owner: dict[str, set[str]] = {}
        sib_ids: dict[str, list[str]] = {}
        read = []
        for p in sib_files:
            try:
                e = json.loads(p.read_text())
            except (ValueError, OSError):
                continue
            read.append({"path": str(p.relative_to(args.siblings)), "sha256": hashlib.sha256(p.read_bytes()).hexdigest()})
            sib_ids.setdefault(e.get("id", "?"), []).append(str(p.relative_to(args.siblings)))
            for t in e.get("match_terms", []) + e.get("code_terms", []):
                sib_owner.setdefault(fold(t), set()).add(e.get("id", "?"))
        id_clash = sorted(set(IDS) & set(sib_ids))
        term_clash = [{"entry": e["id"], "term": fold(t), "sibling_owner": sorted(sib_owner[fold(t)] - {e["id"]})}
                      for e in mine for t in e["match_terms"] + e.get("code_terms", [])
                      if sib_owner.get(fold(t), set()) - {e["id"]}]
        check("sibling-wave2-collisions", not id_clash and not term_clash,
              {"files_read": len(read), "sibling_ids": sorted(sib_ids), "id_clash": id_clash,
               "term_clash": term_clash, "inputs": read})

    # 14. Advisory preview: wave-2 worker files that would change a tree-wide sentence once integrated.
    #     Read-only from sibling worktrees; not a pass/fail check (those branches are unreviewed and moving).
    if args.siblings:
        incoming = {
            "claude-white-noise-coords-iid-2026-11-16": "PhysProof/Analysis/Measure/RapidDecreaseWhiteNoiseCoordinates.lean",
            "claude-transfer-kernel-jentzsch-2026-11-16": "PhysProof/Physics/QFT/Constructive/KernelTransferJentzsch.lean",
            "claude-wilson-temporal-ground-state-2026-11-16": "PhysProof/Physics/QFT/Constructive/WilsonTemporalGroundState.lean",
            "claude-continuous-kernel-jentzsch-2026-11-16": "PhysProof/Analysis/ContinuousKernelJentzsch.lean",
            "claude-real-complex-l2-jentzsch-2026-11-16": "PhysProof/Analysis/RealComplexL2Jentzsch.lean",
            "claude-rapid-decrease-diagonal-gaussian-2026-11-16": "PhysProof/Analysis/Measure/RapidDecreaseDiagonalGaussian.lean",
            "claude-hermite-coefficients-rapid-decrease-2026-11-16": "PhysProof/Physics/Quantum/HermiteRapidDecrease.lean",
            "claude-hermite-function-completeness-2026-11-16": "PhysProof/Physics/Quantum/HermiteCompleteness.lean",
            "claude-minlos-gaussian-moments-wiener-isometry-2026-11-16": "PhysProof/Analysis/Measure/GaussianCylindricalMoments.lean",
        }
        preview = []
        for wt, rel in incoming.items():
            path = args.siblings / wt / rel
            if not path.is_file():
                preview.append({"worktree": wt, "file": rel, "present": False})
                continue
            added = dict(files)
            added[rel] = path.read_text(errors="replace")
            claims_with = tree_claims(added)
            changed = {k: v for k, v in claims_with.items() if v != claims[k]}
            preview.append({"worktree": wt, "file": rel, "present": True,
                            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(), "claims_changed": changed})
        report["incoming_wave2_preview"] = preview

    # 9. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": rejected})

    m = copy.deepcopy(by["white-noise"]); m["match_terms"].append("Gaussian measure")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + [copy.deepcopy(x) for x in mine if x["id"] != "white-noise"],
                          WORKTREE)
    hit = [e for e in r["errors"] if e["code"] == "ambiguous-match-term" and "gaussian measure" in e["detail"]]
    control("collision-mutant: add 'Gaussian measure' to white-noise", bool(hit), hit)

    m = copy.deepcopy(by["jentzsch-theorem"])
    m["match_terms"] = m["match_terms"] + ["spectral gap"]
    r1 = cov.review_freshness(m, WORKTREE)
    r2 = cov.audit_entries(copy.deepcopy(existing) + [m], WORKTREE)
    hit = [e for e in r2["errors"] if e["code"] == "ambiguous-match-term" and e["detail"] == "spectral gap"]
    control("gap-vocabulary-mutant: add 'spectral gap' to jentzsch-theorem (stale and ambiguous)",
            bool(r1["stale"]) and bool(hit), {"stale": r1["stale"], "ambiguous": hit})

    m = copy.deepcopy(by["jentzsch-theorem"])
    m["html"] = m["html"].replace("$Tf&gt;0$ a.e.", "$Tf\\ge0$ a.e.", 1)
    changed = m["html"] != by["jentzsch-theorem"]["html"]
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: weaken positivity-improving (>0) to preserving (>=0) after review",
            changed and bool(r["stale"]), {"html_changed": changed, "stale": r["stale"]})

    m = copy.deepcopy(by["minlos-theorem"])
    m["html"] = m["html"].replace("The σ-algebra is the cylinder σ-algebra, not a Borel one.",
                                  "The σ-algebra is the Borel σ-algebra.", 1)
    changed = m["html"] != by["minlos-theorem"]["html"]
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: claim a Borel sigma-algebra in minlos-theorem after review",
            changed and bool(r["stale"]), {"html_changed": changed, "stale": r["stale"]})

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by["white-noise"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: white-noise receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        wn = root / "PhysProof/Analysis/Measure/RapidDecreaseWhiteNoise.lean"
        original = wn.read_bytes()
        wn.write_bytes(original.replace(
            b"#check @whiteNoise_exists",
            b"theorem whiteNoise_coordinates_iIndep : True := trivial\n#check @whiteNoise_exists", 1))
        r = cov.review_freshness(e, root)
        control("independence-discharge-mutant: a theorem about coordinate independence appears in "
                "RapidDecreaseWhiteNoise.lean; the 'not a stated theorem' review must go stale",
                bool(r["stale"]), r["stale"])
        wn.write_bytes(original)
        hk = root / "PhysProof/Physics/QFT/HKClustering/WhiteNoise.lean"
        hk.write_bytes(hk.read_bytes() + b"\n-- mutant\n")
        r = cov.review_freshness(e, root)
        control("source-drift-mutant: append a line to HKClustering/WhiteNoise.lean", bool(r["stale"]), r["stale"])

    m = copy.deepcopy(by["white-noise"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if "/HKClustering/" not in s["path"]]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop HKClustering/WhiteNoise.lean from the white-noise snapshots", bool(r), r)

    mutated = dict(files)
    mutated["PhysProof/Analysis/Distribution/SchwartzNuclearMutant.lean"] = (
        "instance schwartz_nuclear : IsHilbertNuclear SchwartzSpace4 := sorry\n")
    r = tree_claims(mutated)
    control("tree-claim-mutant: a Schwartz IsHilbertNuclear instance in a new, unbound file",
            r != EXPECTED_CLAIMS, {"isHilbertNuclear_carriers": r["isHilbertNuclear_carriers"]})
    mutated = dict(files)
    mutated["PhysProof/Physics/QFT/Constructive/TransferPIMutant.lean"] = (
        "theorem transferMatrix_pi : PhysProof.Analysis.IsPositivityImproving μ T := sorry\n")
    r = tree_claims(mutated)
    control("tree-claim-mutant: a second positivity-improving lattice operator in a new file",
            r != EXPECTED_CLAIMS, {"files": r["files_mentioning_IsPositivityImproving_outside_analysis"]})
    mutated = dict(files)
    mutated["PhysProof/Analysis/Measure/RapidDecreaseWhiteNoise.lean"] += (
        "\ntheorem whiteNoise_coords : iIndepFun (fun n ω => ω (unitSeq n)) ν := sorry\n")
    r = tree_claims(mutated)
    control("tree-claim-mutant: a coordinate-independence statement (iIndepFun) appears for white noise",
            r != EXPECTED_CLAIMS, {"white_noise_independence_theorems": r["white_noise_independence_theorems"]})
    mutated = dict(files)
    mutated["PhysProof/Analysis/Measure/RapidDecreaseWhiteNoise.lean"] += (
        "\n/-- comment mentioning jentzsch_uniformGap_of_positivityImproving, iIndepFun and\n"
        "instance : IsHilbertNuclear SchwartzSpace4 -/\n-- theorem t : IsPositivityImproving μ T\n")
    r = tree_claims(mutated)
    control("tree-claim-comment-control: names inside comments are not counted (must NOT change the claims)",
            r == EXPECTED_CLAIMS, r)
    controls[-1]["expected"] = "unchanged"

    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
        handle.write('<a href="#haar-measure">Lebesgue measure</a>')
        scratch = handle.name
    try:
        f = sem.lint_file(scratch, catalog=catalog)
    finally:
        Path(scratch).unlink()
    control("semantic-mutant: 'Lebesgue measure' linked to #haar-measure", bool(f), f)

    m = copy.deepcopy(by["jentzsch-theorem"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat one jentzsch scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by["haar-measure"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the entry-definition paragraph", bool(hit), hit)

    m = copy.deepcopy(by["haar-measure"])
    m["html"] = m["html"].replace("<code>suHaar_right_invariant</code>", "<code>normalizedHaar_right_invariant</code>", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent normalizedHaar_right_invariant in haar-measure", bool(r), r)

    m = copy.deepcopy(by["haar-measure"])
    m["html"] = m["html"].replace('href="#gibbs-measure">Gibbs measure', 'href="#wilson-gibbs-measure">Gibbs measure', 1)
    dangling_m = [a for a in re.findall(r'href="#([^"]+)"', m["html"]) if a not in existing_ids]
    control("anchor-mutant: link to a nonexistent #wilson-gibbs-measure", bool(dangling_m), dangling_m)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 11. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls": [(c["name"], c["rejected"]) for c in controls],
                      "popup_chars": {i: p["chars"] for i, p in popups.items()},
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

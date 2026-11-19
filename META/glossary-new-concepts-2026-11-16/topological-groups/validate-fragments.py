#!/usr/bin/env python3
"""Validate the four topological-group glossary fragments against the base catalogue, read-only.

Run from the worktree root:
  python3 META/glossary-new-concepts-2026-11-16/topological-groups/validate-fragments.py \
      --main /home/mischa/projects/PhysProof

Adapted from META/glossary-new-concepts-2026-11-15/validate-fragments.py. It uses the
repository's own checkers (scripts/check-glossary-coverage.py, scripts/check-glossary-semantic.py
and the popup extractor of scripts/build-glossary.py, loaded without executing that generator's
top level). The existing catalogue is read from Git at BASE. Additions over the precedent:

  * code names must be DECLARED (not merely mentioned) in the entry's bound sources, or be a
    Mathlib declaration found in the pinned Mathlib checkout and cited as an external source;
  * the entries' negative scope claims are re-derived from the BASE tree by grep classifiers
    (covering maps, simple connectivity of Spin, IsSimpleGroup, Gleason-Yamabe), and each
    classifier is shown to fire on an injected counter-line;
  * match terms are checked against the wave-2 sibling packages' proposed ids and terms
    (recorded from the loop's tasks2.json) and against any sibling fragments present on disk;
  * the advisory coverage-proposals.json additions must resolve and add no coverage errors;
  * repair round (2026-11-19): literal regression guards keep out the three first-version
    phrasings that independent verifiers showed claimed more than the cited Lean, each guard
    shown to fire when its first-version sentence is re-inserted.

Nothing outside this directory is written; mutation controls run in temporary directories that
are deleted afterwards. Writes validation.json beside this script; exits nonzero on any failure.
"""
from __future__ import annotations

import argparse
import ast
import copy
import glob
import hashlib
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parents[2]
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
MATHLIB_REV = "9d581dfff2e41de989072ea63abf3daf69311520"
IDS = ["topological-group", "normal-subgroup-simple-group", "no-small-subgroups", "covering-map"]

# Mathlib names allowed in <code> spans or code_terms: name -> file in the pinned Mathlib.
MATHLIB_DECLS = {
    "IsTopologicalGroup": "Mathlib/Topology/Algebra/Group/Defs.lean",
    "connectedComponentOfOne": "Mathlib/Topology/Algebra/Group/Subgroup.lean",
    "IsSimpleGroup": "Mathlib/GroupTheory/Subgroup/Simple.lean",
    "IsCoveringMap": "Mathlib/Topology/Covering/Basic.lean",
    "IsEvenlyCovered": "Mathlib/Topology/Covering/Basic.lean",
    "SimplyConnectedSpace": "Mathlib/AlgebraicTopology/FundamentalGroupoid/SimplyConnected.lean",
}
RAW = f"https://raw.githubusercontent.com/leanprover-community/mathlib4/{MATHLIB_REV}/"

# Wave-2 sibling glossary packages (loop tasks2.json, sha256 below): proposed ids and the
# matching phrases their targets name. Our ids and terms must not collide with them.
TASKS2_SHA256 = "1d5df53906c850b3d91baec3be03345e8daf57f6f013b8a9d9e96354012740ef"
SIBLING_IDS = {
    "fourier-transform", "l2-function-space", "strong-operator-topology", "mass-shell", "spectrum-condition",
    "poincare-cover", "klein-gordon-equation", "povm", "trace-distance-helstrom", "holevo-quantity",
    "maximally-entangled-state", "perfect-tensor", "cluster-state", "parent-hamiltonian", "clifford-algebra",
    "chiral-spinor", "exterior-algebra", "special-orthogonal-group", "root-system", "cartan-matrix",
    "cartan-subalgebra", "simple-lie-algebra", "quaternions", "octonions", "g2", "haar-measure",
    "jentzsch-theorem", "minlos-theorem", "white-noise",
}
SIBLING_TERMS = [
    "Fourier transform", "Fourier transforms", "Fourier series", "Riemann–Lebesgue lemma", "L² space", "L²(μ)",
    "square-integrable functions", "strong operator topology", "strong operator convergence", "Poincaré cover",
    "SL(2,ℂ)", "Bell state", "Bell pair", "cluster state", "graph state", "parent Hamiltonian", "root system",
    "simple roots", "Cartan matrix", "Dynkin diagram", "simple Lie algebra", "semisimple Lie algebra", "Lie ideal",
    "exceptional group G2", "Haar measure", "normalized Haar measure", "product Haar measure",
    "Jentzsch's theorem", "Perron–Frobenius theorem", "positivity-improving", "Minlos's theorem",
    "Bochner–Minlos theorem", "white noise", "Gaussian white noise", "discrete white noise",
]
# Repair round (2026-11-19): first-version phrasings an independent verifier showed claim more than the Lean.
REPAIRED_PHRASINGS = [
    ("normal-subgroup-simple-group", r"[Aa]bstract simplicity is proved for PSU",
     "psu_algebraically_simple proves only the normal-subgroup dichotomy; no IsSimpleGroup instance for PSU(n)"),
    ("no-small-subgroups", r"does not make a carrier a Lie group",
     "compact T2 NSS groups are Lie groups mathematically; Lean merely derives no Lie structure"),
    ("covering-map", r"PoincareCover\s*(?:are|is) algebraic",
     "PoincareCover carries a topology and sl2c_to_lorentz is proved continuous"),
]
# The first-version sentences, used as mutants: re-inserting each must trip its guard.
FIRST_VERSION_SENTENCES = {
    "normal-subgroup-simple-group": "Abstract simplicity is proved for PSU(n) = SU(n)/center, n ≥ 2 "
                                    "(<code>psu_algebraically_simple</code>).",
    "no-small-subgroups": "The field does not make a carrier a Lie group.",
    "covering-map": "<code>SU2_double_covers_SO3</code> and the SL(2,ℂ) <code>PoincareCover</code> are algebraic.",
}

# Phrases the item text assigns to this package although a sibling might reach for them.
OWNED_HERE = {"double cover": "covering-map (relativistic-kinematics target: not 'double cover')"}


def load(name: str, path: Path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def popup_extractor():
    tree = ast.parse((WORKTREE / "scripts/build-glossary.py").read_text())
    keep = [n for n in tree.body if isinstance(n, (ast.Import, ast.ImportFrom))
            or (isinstance(n, (ast.ClassDef, ast.FunctionDef)) and n.name in {"Text", "PopupText", "plain",
                                                                               "definition_text"})]
    namespace: dict = {}
    exec(compile(ast.Module(body=keep, type_ignores=[]), "build-glossary-subset", "exec"), namespace)
    return namespace["definition_text"]


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(WORKTREE), *args], check=True, capture_output=True, text=True).stdout


def git_show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


def git_grep(pattern: str, ignore_case: bool = False) -> list[tuple[str, str]]:
    """(path, line) hits for an extended regex over PhysProof/*.lean at BASE."""
    args = ["git", "-C", str(WORKTREE), "grep", "-n", "-E"] + (["-i"] if ignore_case else []) + \
        [pattern, BASE, "--", "PhysProof/*.lean"]
    out = subprocess.run(args, capture_output=True, text=True).stdout
    hits = []
    for row in out.splitlines():
        _, path, _, line = row.split(":", 3)
        hits.append((path, line))
    return hits


def error_keys(result: dict) -> Counter:
    return Counter((e["code"], e.get("term", ""), e["detail"]) for e in result["errors"])


DECL = r"^[ \t]*(?:@\[[^\]]*\][ \t]*)?(?:(?:private|protected|noncomputable|unsafe|partial|local)[ \t]+)*" \
       r"(?:theorem|lemma|def|abbrev|structure|instance|class|axiom|inductive|opaque)[ \t]+(?:[\w.']+\.)?{name}(?![\w'])"
FIELD = r"^[ \t]+{name}[ \t]*:"


# ---------------------------------------------------------------- negative-claim classifiers
# Each returns the offending hits; an empty list supports the entry's sentence.

def covering_claim(hits: list[tuple[str, str]]) -> list:
    """Covering-map statements exist only for Spin(n) -> SO(n): every hit is in EuclideanSpinCovering.lean
    or is a use of toSpecialOrthogonal_isCoveringMap."""
    return [h for h in hits if not h[0].endswith("/EuclideanSpinCovering.lean")
            and "toSpecialOrthogonal_isCoveringMap" not in h[1]]


def spin_simply_connected_claim(texts: dict[str, str]) -> list:
    """No SimplyConnectedSpace statement about a Spin carrier (multi-line aware)."""
    pat = re.compile(r"SimplyConnectedSpace\s*\(?\s*(?:[\w.]*\.)?(?:Spin|Spin10)\b")
    return [(p, m.group(0)) for p, t in texts.items() for m in pat.finditer(t)]


def simple_group_claim(hits: list[tuple[str, str]]) -> list:
    """IsSimpleGroup occurs only as the E8 instance and the YMGaugeGroup field."""
    allowed = {"PhysProof/Algebra/LieGroup/E8GeckCompactGroupSimplicity.lean",
               "PhysProof/Physics/Classical/YangMillsClassical.lean"}
    return [h for h in hits if h[0] not in allowed]


def gleason_claim(hits: list[tuple[str, str]]) -> list:
    """No declaration whose name mentions Gleason, Yamabe, Montgomery-Zippin or Hilbert's fifth problem."""
    # First run (2026-11-19) flagged zippingRecoversLanguageTrees and Montgomery's pair-correlation
    # conjecture: surname substrings are not a name census. Match the theorem's own names only.
    pat = re.compile(r"(?:theorem|lemma|def|axiom|instance|abbrev|structure|class|opaque)\s+[\w.']*"
                     r"(?:gleason|yamabe|montgomery_?zippin|hilbert_?fifth|no_?small_?subgroups?_?lie|lie_?of_?nss)", re.I)
    return [h for h in hits if pat.search(h[1])]


def mathlib_nss_claim(root: Path) -> list:
    pat = re.compile(r"no small subgroup|NoSmallSubgroup|noSmallSubgroup|Hilbert's fifth|Yamabe|Montgomery.{0,3}Zippin", re.I)
    found = []
    for dirpath, _, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                path = Path(dirpath) / f
                text = path.read_text(errors="replace")
                for m in pat.finditer(text):
                    found.append((str(path.relative_to(root)), m.group(0)))
    return found


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--main", type=Path, default=None, help="main checkout, read-only, for drift and Mathlib")
    args = parser.parse_args()
    cov = load("glossary_coverage", WORKTREE / "scripts/check-glossary-coverage.py")
    sem = load("glossary_semantic", WORKTREE / "scripts/check-glossary-semantic.py")
    definition_text = popup_extractor()
    existing = json.loads(git_show("dashboard/src/data/glossary-entries.json"))
    mine = [json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS]
    report: dict = {"base": BASE, "existing_entries": len(existing), "new_entries": len(mine), "checks": {}}
    failures: list[str] = []

    def check(name: str, ok: bool, detail) -> None:
        report["checks"][name] = {"ok": bool(ok), "detail": detail}
        if not ok:
            failures.append(name)

    # 1. Premise: ids are new in the catalogue and do not reuse a sibling package's proposed id.
    existing_ids = {e["id"] for e in existing}
    check("ids-are-new", not (existing_ids & set(IDS)) and not (SIBLING_IDS & set(IDS)),
          {"in_catalogue": sorted(existing_ids & set(IDS)), "in_sibling_packages": sorted(SIBLING_IDS & set(IDS))})

    # 2. Collision of automatic matching vocabulary (prose and code), normalized as the browser does,
    #    against the base catalogue, internally, and against sibling-proposed terms.
    owner: dict[str, set[str]] = {}
    for e in existing:
        for t in e.get("match_terms", []) + e.get("code_terms", []):
            owner.setdefault(cov.normalize_term(t), set()).add(e["id"])
    sibling = {cov.normalize_term(t) for t in SIBLING_TERMS}
    collisions, sib_hits, internal = [], [], Counter()
    for e in mine:
        for t in e["match_terms"] + e.get("code_terms", []):
            k = cov.normalize_term(t)
            internal[k] += 1
            if k in owner:
                collisions.append({"entry": e["id"], "term": t, "existing_owner": sorted(owner[k])})
            if k in sibling:
                sib_hits.append({"entry": e["id"], "term": t})
    dup = [k for k, n in internal.items() if n > 1]
    check("match-term-collisions", not collisions and not dup and not sib_hits,
          {"collisions": collisions, "duplicates": dup, "sibling_term_hits": sib_hits,
           "terms_checked": sum(internal.values()), "sibling_terms_checked": len(sibling),
           "tasks2_sha256": TASKS2_SHA256, "owned_here": OWNED_HERE})

    #    Sibling fragments already on disk (environment-dependent; informational unless a collision).
    on_disk, disk_hits = [], []
    for f in sorted(glob.glob(str(WORKTREE.parent / "claude-gloss-*-2026-11-16" / "META" / "*" / "*" / "entries" / "*.json"))):
        if str(HERE) in f:
            continue
        try:
            e = json.loads(Path(f).read_text())
        except (OSError, ValueError):
            continue
        on_disk.append(e.get("id"))
        terms = {cov.normalize_term(t) for t in e.get("match_terms", []) + e.get("code_terms", [])}
        for m in mine:
            for t in m["match_terms"] + m.get("code_terms", []):
                if cov.normalize_term(t) in terms or e.get("id") == m["id"]:
                    disk_hits.append({"ours": m["id"], "theirs": e.get("id"), "term": t, "file": f})
    check("sibling-fragments-on-disk", not disk_hits, {"fragments_seen": on_disk, "collisions": disk_hits})

    # 3. Structural audit with the repository checker: errors introduced by adding the fragments.
    baseline = cov.audit_entries(copy.deepcopy(existing), WORKTREE)
    combined = cov.audit_entries(copy.deepcopy(existing) + copy.deepcopy(mine), WORKTREE)
    introduced = error_keys(combined) - error_keys(baseline)
    check("audit-entries-introduced-errors", not introduced,
          {"introduced": [list(k) for k in introduced], "baseline_errors_environment_only": sum(error_keys(baseline).values()),
           "combined_match_terms": combined["match_terms"], "baseline_match_terms": baseline["match_terms"]})
    newly_bound = [i for i in IDS if i not in combined["unreviewed_entries"] and i not in combined["unbound_source_reviews"]]
    check("fragments-count-as-evidence-bound", newly_bound == IDS, {"bound": newly_bound})
    #    Any subset can be inserted: no fragment links to another new fragment.
    cross = [(e["id"], h) for e in mine for h in re.findall(r'href="#([^"]+)"', e["html"]) if h in IDS]
    check("no-links-between-new-fragments", not cross, cross)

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

    # 6. Popup definition extraction and length against the base catalogue.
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
    def lint(html: str, catalog_entries: list[dict]) -> list:
        catalog = sem.catalog_terms(catalog_entries)
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as handle:
            handle.write(html)
            scratch = handle.name
        try:
            return sem.lint_file(scratch, catalog=catalog)
        finally:
            Path(scratch).unlink()

    findings = lint("\n".join(e["html"] for e in mine), existing + mine)
    check("semantic-links", not findings, findings)

    # 8. Every name in <code> and every code_term is declared in the entry's BASE sources, names a bound
    #    module, or is a Mathlib declaration present in the pinned checkout and cited by the entry.
    mathlib_root = (args.main / ".lake/packages/mathlib") if args.main else None

    def unresolved_names(entries: list[dict]) -> list[dict]:
        missing = []
        for e in entries:
            local = e["source_references"]
            corpus = {p: git_show(p).decode() for p in local}
            urls = e["review"]["sources"]
            names = re.findall(r"<code>([^<]+)</code>", e["html"]) + e.get("code_terms", [])
            for name in names:
                if name.endswith(".lean") or any(name == Path(p).stem for p in local):
                    continue
                leaf = name.split(".")[-1]
                if any(re.search(DECL.format(name=re.escape(leaf)), t, re.M) or re.search(FIELD.format(name=re.escape(leaf)), t, re.M)
                       for t in corpus.values()):
                    continue
                if name in MATHLIB_DECLS and mathlib_root is not None:
                    rel = MATHLIB_DECLS[name]
                    text = (mathlib_root / rel).read_text()
                    declared = re.search(DECL.format(name=re.escape(leaf)), text, re.M)
                    cited = any(u.startswith(RAW) for u in urls)
                    if declared and cited:
                        continue
                missing.append({"entry": e["id"], "name": name})
        return missing

    unresolved = unresolved_names(mine)
    names_checked = sum(len(re.findall(r"<code>([^<]+)</code>", e["html"])) + len(e.get("code_terms", [])) for e in mine)
    mathlib_rev_ok = None
    if args.main:
        manifest = json.loads(git_show("lake-manifest.json"))
        mathlib_rev_ok = any(p["name"] == "mathlib" and p.get("rev") == MATHLIB_REV for p in manifest["packages"])
    check("code-names-resolve", not unresolved and mathlib_root is not None and mathlib_rev_ok,
          {"unresolved": unresolved, "names_checked": names_checked, "mathlib_manifest_rev_matches": mathlib_rev_ok})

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

    # 9. Negative scope claims, re-derived from BASE.
    cover_hits = git_grep(r"(Is|is)CoveringMap|IsEvenlyCovered")
    sc_files = sorted({p for p, _ in git_grep(r"SimplyConnectedSpace")})
    sc_texts = {p: git_show(p).decode() for p in sc_files}
    simple_hits = git_grep(r"IsSimpleGroup")
    gleason_hits = git_grep(r"gleason|yamabe|montgomery|zippin|hilbert.{0,3}s? fifth", ignore_case=True)
    claims = {
        "covering-only-spin-to-so": covering_claim(cover_hits),
        "no-spin-simply-connected": spin_simply_connected_claim(sc_texts),
        "issimplegroup-only-e8-and-ymgaugegroup": simple_group_claim(simple_hits),
        "no-gleason-yamabe-declaration": gleason_claim(gleason_hits),
    }
    if mathlib_root is not None:
        claims["pinned-mathlib-has-no-nss"] = mathlib_nss_claim(mathlib_root / "Mathlib")
    check("negative-scope-claims", all(not v for v in claims.values()) and mathlib_root is not None,
          {"violations": claims, "covering_hits_examined": len(cover_hits), "simply_connected_files": sc_files,
           "issimplegroup_hits": simple_hits, "gleason_mentions_examined": len(gleason_hits)})

    # 9b. Repair-round regression guards (independent verifiers, 2026-11-19). Each pattern is a phrasing of the
    #     first version that claimed more than the cited Lean: PSU(n) 'abstract simplicity' (the theorem proves the
    #     normal-subgroup dichotomy only, not IsSimpleGroup's nontriviality conjunct); NSS 'does not make a carrier a
    #     Lie group' (mathematically false for compact T2 NSS groups; the formal point is that Lean derives no Lie
    #     structure); PoincareCover 'algebraic' (it has a topology and sl2c_to_lorentz is proved continuous).
    #     Literal guards only: they stop these phrasings returning, they do not judge new wording.
    def regressions(entries: list[dict]) -> list[dict]:
        found = []
        for e in entries:
            prose = re.sub(r"<[^>]+>", "", e["html"])
            for entry_id, pattern, why in REPAIRED_PHRASINGS:
                if e["id"] == entry_id and re.search(pattern, prose):
                    found.append({"entry": entry_id, "pattern": pattern, "why": why})
        return found

    check("repair-regression-guards", not regressions(mine), regressions(mine))

    # 10. Mutation controls: each mutant must be rejected by the same instruments.
    controls = []

    def control(name: str, rejected: bool, observed) -> None:
        controls.append({"name": name, "expected": "rejected", "observed": observed, "rejected": bool(rejected)})

    by = {e["id"]: e for e in mine}

    m = copy.deepcopy(by["topological-group"]); m["match_terms"].append("connected component")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + [copy.deepcopy(e) for e in mine if e["id"] != m["id"]], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "ambiguous-match-term" and "connected component" in x["detail"]]
    control("collision-mutant: add 'connected component' (owned by connectivity) to topological-group", hit, hit)

    m = copy.deepcopy(by["covering-map"]); m["match_terms"].append("Spin(n)")
    r = cov.audit_entries(copy.deepcopy(existing) + [m] + [copy.deepcopy(e) for e in mine if e["id"] != m["id"]], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "ambiguous-match-term" and "spin(n)" in x["detail"]]
    control("collision-mutant: add 'Spin(n)' (owned by spin-group-spinor) to covering-map", hit, hit)

    m = copy.deepcopy(by["no-small-subgroups"]); m["match_terms"].append("Haar measure")
    k = cov.normalize_term("Haar measure")
    control("sibling-collision-mutant: add 'Haar measure' (measure-operator package) to no-small-subgroups",
            k in sibling, {"term": "Haar measure", "in_sibling_terms": k in sibling})

    m = copy.deepcopy(by["covering-map"])
    m["html"] = m["html"].replace("two-sheeted", "three-sheeted", 1)
    r = cov.review_freshness(m, WORKTREE)
    control("wording-mutant: covering-map 'two-sheeted' -> 'three-sheeted' after review", r["stale"], r["stale"])

    m = copy.deepcopy(by["normal-subgroup-simple-group"]); m["match_terms"] = m["match_terms"] + ["kernel"]
    r = cov.review_freshness(m, WORKTREE)
    control("matching-mutant: add bare 'kernel' to normal-subgroup-simple-group after review", r["stale"], r["stale"])

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        e = by["covering-map"]
        receipt_path = e["review"]["receipt"]["path"]
        for rel in [receipt_path] + [s["path"] for s in e["review"]["source_snapshots"]]:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORKTREE / rel, root / rel)
        clean = cov.review_freshness(e, root)
        tampered = (root / receipt_path).read_text().replace("new-source-reviewed-concept", "source-verified")
        (root / receipt_path).write_text(tampered)
        r = cov.review_freshness(e, root)
        control("receipt-tamper-mutant: covering-map receipt disposition edited after hashing (clean copy first)",
                bool(r["errors"]) and clean["bound"] and not clean["errors"] and not clean["stale"],
                {"clean_copy": clean, "tampered": r["errors"]})
        (root / receipt_path).write_bytes((WORKTREE / receipt_path).read_bytes())
        src = root / "PhysProof/Algebra/LieGroup/EuclideanSpinCovering.lean"
        original = src.read_bytes()
        injected = b"\ntheorem spin_simplyConnected (n : \xe2\x84\x95) (hn : 3 \xe2\x89\xa4 n) : SimplyConnectedSpace (Spin n) := by\n  sorry\n"
        src.write_bytes(original + injected)
        r = cov.review_freshness(e, root)
        mutated_texts = dict(sc_texts)
        mutated_texts["PhysProof/Algebra/LieGroup/EuclideanSpinCovering.lean"] = (original + injected).decode()
        hit = spin_simply_connected_claim(mutated_texts)
        control("claim-drift-mutant: a Spin simple-connectivity theorem appears in EuclideanSpinCovering.lean; "
                "review must go stale AND the 'not proved' classifier must fire",
                bool(r["stale"]) and bool(hit), {"stale": r["stale"], "classifier": hit})
        src.write_bytes(original)

    hit = covering_claim(cover_hits + [("PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean",
                                        "theorem SU2_to_SO3_isCoveringMap : IsCoveringMap SU2_to_SO3 := by")])
    control("claim-drift-mutant: an IsCoveringMap statement for SU2_to_SO3 appears; the 'no covering property "
            "is stated' classifier must fire", hit, hit)
    hit = covering_claim(cover_hits + [("PhysProof/Physics/QFT/FreeField/FockPoincareStrongContinuity.lean",
                                        "theorem sl2c_to_lorentz_isCoveringMap : IsCoveringMap sl2c_to_lorentz := by")])
    control("claim-drift-mutant: an IsCoveringMap statement for sl2c_to_lorentz appears; the 'no covering property "
            "is stated for either' classifier must fire", hit, hit)
    hit = simple_group_claim(simple_hits + [("PhysProof/Algebra/LieGroup/SOConnectivity.lean",
                                             "instance : IsSimpleGroup (SpecialOrthogonalGroup 3) := by")])
    control("claim-drift-mutant: a new IsSimpleGroup instance for SO(3) appears; the census classifier must fire",
            hit, hit)
    hit = simple_group_claim(simple_hits + [("PhysProof/Algebra/LieGroup/SOConnectivity.lean",
                                             "instance (n : ℕ) [Fact (2 ≤ n)] : IsSimpleGroup (SpecialUnitaryGroup n ⧸ "
                                             "Subgroup.center (SpecialUnitaryGroup n)) := by")])
    control("claim-drift-mutant: an IsSimpleGroup instance for PSU(n) appears; the classifier behind 'no "
            "IsSimpleGroup instance is stated for it' must fire", hit, hit)
    hit = gleason_claim(gleason_hits + [("PhysProof/Algebra/LieGroup/CompactSimple.lean",
                                         "theorem gleason_yamabe_lie_of_nss (G : Type*) :")])
    control("claim-drift-mutant: a Gleason-Yamabe theorem appears; the 'not formalized' classifier must fire",
            hit, hit)

    m = copy.deepcopy(by["no-small-subgroups"])
    m["review"]["source_snapshots"] = [s for s in m["review"]["source_snapshots"] if not s["path"].endswith("SOConnectivity.lean")]
    r = unbound_mentions([m])
    control("unbound-mention-mutant: drop SOConnectivity.lean from the no-small-subgroups snapshots", r, r)

    f = lint('<a href="#spin-group-spinor">covering map</a>', existing + mine)
    control("semantic-mutant: 'covering map' linked to #spin-group-spinor", f, f)

    m = copy.deepcopy(by["covering-map"])
    m["html"] = m["html"].replace("toSpecialOrthogonal_two_sheeted", "toSpecialOrthogonal_three_sheeted", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite nonexistent toSpecialOrthogonal_three_sheeted in covering-map", r, r)
    m = copy.deepcopy(by["covering-map"])
    m["source_references"] = [p for p in m["source_references"] if not p.endswith("FockPoincareStrongContinuity.lean")]
    r = unresolved_names([m])
    control("binding-mutant: drop FockPoincareStrongContinuity.lean from covering-map; the repair-round citation "
            "continuous_sl2c_to_lorentz must become unresolved", any(x["name"] == "continuous_sl2c_to_lorentz" for x in r), r)
    m = copy.deepcopy(by["no-small-subgroups"])
    m["html"] = m["html"].replace("<code>noSmallSubgroups_of_faithful_hom</code>",
                                  "<code>noSmallSubgroups_of_faithful_hom</code> and <code>IsLieGroupOfNSS</code>", 1)
    r = unresolved_names([m])
    control("declaration-mutant: cite a Gleason-Yamabe-style Mathlib name IsLieGroupOfNSS that does not exist", r, r)
    m = copy.deepcopy(by["covering-map"])
    m["html"] = m["html"].replace("(<code>existsUnique_pointedLift</code>)",
                                  "(<code>existsUnique_pointedLift</code>, <code>existsUnique_continuousMap_lifts</code>)", 1)
    r = unresolved_names([m])
    mentioned = any(re.search(r"(?<![\w'])existsUnique_continuousMap_lifts(?![\w'])", git_show(p).decode())
                    for p in m["source_references"])
    control("mention-is-not-declaration-mutant: cite Mathlib's existsUnique_continuousMap_lifts, which the bound "
            "SpecialUnitarySpinLift.lean mentions but does not declare (the 2026-11-15 leaf-occurrence rule "
            "would accept it)", bool(r) and mentioned, {"unresolved": r, "mentioned_in_bound_source": mentioned})

    m = copy.deepcopy(by["topological-group"])
    scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
    m["html"] = m["html"].replace(scope, scope + "\n" + scope, 1)
    grown = len(definition_text(m["html"]))
    control("length-mutant: repeat the topological-group scope paragraph (popup must exceed the base maximum)",
            grown > base_max, {"chars": grown, "base_max": base_max})

    m = copy.deepcopy(by["topological-group"]); m["html"] = m["html"].replace('class="entry-definition"', 'class="entry-scope"', 1)
    r = cov.audit_entries([m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "definition-count"]
    control("markup-mutant: remove the entry-definition paragraph", hit, hit)

    m = copy.deepcopy(by["normal-subgroup-simple-group"])
    m["html"] = m["html"].replace('href="#compact-simple-lie-group"', 'href="#covering-map"', 1)
    r = cov.audit_entries(copy.deepcopy(existing) + [m], WORKTREE)
    hit = [x for x in r["errors"] if x["code"] == "broken-cross-reference"]
    control("subset-insertion-mutant: link normal-subgroup-simple-group to the new covering-map id and insert it alone",
            hit, hit)

    for entry_id, sentence in FIRST_VERSION_SENTENCES.items():
        m = copy.deepcopy(by[entry_id])
        scope = re.search(r'<p class="entry-scope">.*?</p>', m["html"], flags=re.S).group(0)
        m["html"] = m["html"].replace(scope, scope[:-len("</p>")] + " " + sentence + "</p>", 1)
        r = regressions([m])
        control(f"regression-mutant: re-insert the first-version sentence into {entry_id}'s scope paragraph",
                any(x["entry"] == entry_id for x in r), r)

    report["controls"] = controls
    check("mutation-controls-all-rejected", all(c["rejected"] for c in controls),
          [c["name"] for c in controls if not c["rejected"]])

    # 11. Advisory coverage additions: ids resolve after insertion and merging adds no coverage errors.
    proposals_path = HERE / "coverage-proposals.json"
    if proposals_path.exists():
        proposals = json.loads(proposals_path.read_text())
        ids_after = existing_ids | set(IDS)
        mapping = json.loads(git_show("dashboard/src/data/glossary-coverage.json"))
        additions = proposals["source_domain_term_additions"]
        bad = [(p, t) for p, r in additions.items() for t in r["add_terms"] if t not in ids_after]
        missing_domain = [p for p in additions if p not in mapping["source_domains"]]
        inventory = cov.discover(WORKTREE)
        before = cov.audit_mapping(copy.deepcopy(mapping), ids_after, inventory, WORKTREE)
        merged = copy.deepcopy(mapping)
        for p, r in additions.items():
            terms = merged["source_domains"][p]["terms"]
            merged["source_domains"][p]["terms"] = terms + [t for t in r["add_terms"] if t not in terms]
        after = cov.audit_mapping(merged, ids_after, inventory, WORKTREE)
        added = error_keys(after) - error_keys(before)
        bad_hash = [r["path"] for r in proposals.get("advisory_module_concept_links", [])
                    if hashlib.sha256(git_show(r["path"])).hexdigest() != r["sha256"]]
        bad_link_terms = [(r["path"], t) for r in proposals.get("advisory_module_concept_links", [])
                          for t in r["concepts"] if t not in ids_after]
        check("coverage-proposals", not bad and not missing_domain and not added and not bad_hash and not bad_link_terms,
              {"unknown_terms": bad, "missing_domains": missing_domain, "added_errors": [list(k) for k in added],
               "hash_mismatch": bad_hash, "unknown_link_terms": bad_link_terms,
               "hard_coverage_errors_before": sum(error_keys(before).values()),
               "hard_coverage_errors_after": sum(error_keys(after).values())})

    # 12. Corpus reach (read-only, main checkout): lexical mentions only, not a definition review.
    if args.main:
        corpus = cov.corpus_report(existing + mine, args.main)
        report["corpus_reach"] = {i: corpus["term_occurrences"].get(i, 0) for i in IDS}
        report["corpus_files"] = corpus["file_count"]

    report["failures"] = failures
    (HERE / "validation.json").write_text(json.dumps(report, indent=1, ensure_ascii=False, default=str) + "\n")
    print(json.dumps({"failures": failures, "checks": {k: v["ok"] for k, v in report["checks"].items()},
                      "controls_rejected": f'{sum(c["rejected"] for c in controls)}/{len(controls)}',
                      "corpus_reach": report.get("corpus_reach")}, indent=1, ensure_ascii=False))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

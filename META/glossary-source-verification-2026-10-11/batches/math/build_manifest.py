"""Validate the complete owned receipt set and write its aggregate evidence manifest.

This checks evidence identity and completeness; it is not a mathematical verifier.
"""
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
BASE = "1b243a5077a9464ed7bb6b209b4407e67916832b"
BASELINE = "4aa3d046db74ae1f0c6d377a11b331bb6dac66e4"
MATHLIB_REV = "0c154d67103f74be3a0f2c509f72ccbf5be9f2a7"
MATHLIB = Path("/home/mischa/.codex/worktrees/glossary-final-review/PhysProof/.lake/packages/mathlib")
MATHLIB_PREFIX = f"https://github.com/leanprover-community/mathlib4/blob/{MATHLIB_REV}/"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git_bytes(root, rev, path):
    return subprocess.check_output(["git", "show", f"{rev}:{path}"], cwd=root)


frozen = json.loads(git_bytes(ROOT, BASELINE, "dashboard/src/data/glossary-entries.json"))
expected = {e["id"]: e for e in frozen if e["category"]["id"] in
            {"sec-math", "sec-phys-found", "sec-extended"} and e["review"] is None}
assigned = {e["id"]: e for e in json.loads((HERE / "baseline.json").read_text())}
assert assigned == expected and len(expected) == 178

receipts = {}
source_inventory = {}
local_verified = set()
mathlib_verified = set()
for p in sorted((HERE / "entries").glob("*.json")):
    r = json.loads(p.read_text())
    id = r["id"]
    assert id not in receipts and id == p.stem == r["entry"]["id"]
    assert id in expected and r["entry"]["review"]
    for key in ("id", "title", "category", "aliases", "match_terms", "code_terms"):
        assert r["entry"].get(key) == expected[id].get(key), (id, key)
    assert r["entry"]["review"]["date"] == "2026-10-11"
    assert r["entry"]["review"]["source_revision"] == BASE
    assert r["evidence"]["findings"] and r["evidence"]["sources"]
    assert r["evidence"]["disposition"] == "corrected-and-source-reviewed"
    assert r["entry"]["source_references"] == [s["path_or_url"] for s in r["evidence"]["sources"]]
    for s in r["evidence"]["sources"]:
        path = s["path_or_url"]
        assert s["lines_or_sections"] and s["supports"] and s["revision_or_access_date"]
        if not path.startswith("https://"):
            assert s["revision_or_access_date"] == "Git revision " + BASE
            assert sha((ROOT / path).read_bytes()) == s["sha256_if_local"]
            assert sha(git_bytes(ROOT, BASE, path)) == s["sha256_if_local"]
            local_verified.add(path)
        elif path.startswith(MATHLIB_PREFIX):
            local_path = path.removeprefix(MATHLIB_PREFIX)
            assert s["revision_or_access_date"] == "Git revision " + MATHLIB_REV
            assert sha((MATHLIB / local_path).read_bytes()) == s["sha256_if_local"]
            assert sha(git_bytes(MATHLIB, MATHLIB_REV, local_path)) == s["sha256_if_local"]
            mathlib_verified.add(local_path)
        else:
            assert s["sha256_if_local"] is None and s["revision_or_access_date"] == "accessed 2026-10-11"
        key = (path, s["revision_or_access_date"], s["sha256_if_local"])
        if key not in source_inventory:
            source_inventory[key] = {k: s[k] for k in ("path_or_url", "revision_or_access_date", "sha256_if_local")}
            source_inventory[key]["entry_ids"] = []
        source_inventory[key]["entry_ids"].append(id)
    receipts[id] = r
assert set(receipts) == set(expected)

progress = json.loads((HERE / "progress.json").read_text())
assert set(progress["reviewed"]) == set(expected)
assert progress["remaining"] == progress["unresolved"] == []
findings = json.loads((HERE / "source-findings.json").read_text())
for f in findings["findings"]:
    assert sha(git_bytes(ROOT, BASE, f["path"])) == f["sha256"]
    assert f["line"] > 0 and f["proposed_correction"] and f["status"]
subprocess.run(["python3", str(HERE / "validate.py")], cwd=ROOT, check=True)

parent_ids = {r["id"] for r in json.loads((HERE / "parent-supplement01.json").read_text())["entries"]}
physics_ids = {r["id"] for p in HERE.glob("physics-supplement*.json") for r in json.loads(p.read_text())["entries"]}
assert len(parent_ids) == 17 and len(physics_ids) == 22 and not parent_ids & physics_ids
assert (parent_ids | physics_ids) <= set(expected)

manifest = {
    "task": "glossary-source-math-2026-10-11",
    "date": "2026-10-11",
    "branch": "codex/glossary-review-math",
    "source_revision": BASE,
    "baseline_revision": BASELINE,
    "mathlib_revision": MATHLIB_REV,
    "scope": "Complete source review of the 178 previously pending entries in sec-math, sec-phys-found and sec-extended from the frozen 624-entry baseline. Per-entry proposals only; canonical glossary, Lean sources and generated artifacts untouched.",
    "counts": {
        "assigned": len(expected), "reviewed": len(receipts), "remaining": 0,
        "unresolved_definition_reviews": 0,
        "categories": dict(sorted(Counter(r["entry"]["category"]["id"] for r in receipts.values()).items())),
        "dispositions": dict(Counter(r["evidence"]["disposition"] for r in receipts.values())),
        "unique_cited_sources": len(source_inventory),
        "local_project_files_hash_verified": len(local_verified),
        "pinned_mathlib_files_hash_verified": len(mathlib_verified),
        "source_findings": len(findings["findings"]),
    },
    "review_method": {
        "checks": ["Definition, prerequisites, example/analogy and scope compared with actual source declarations and primary documentation.", "Full corrected prose authored with visible model/API/empirical limits.", "Stable IDs, titles, categories, aliases, prose-match forms and code-only forms preserved.", "Every local project and Mathlib source hash compared with both inspected bytes and exact Git revision.", "All 178 proposals overlaid on the frozen 624-entry glossary: zero structural errors."],
        "attribution": {
            "batch_owner_primary_reviews": len(receipts) - len(parent_ids) - len(physics_ids),
            "coordinator_primary_reviews": len(parent_ids),
            "physics_reviewer_primary_reviews": len(physics_ids),
            "integration_review": "Batch owner inspected all delegated proposed wording and source identities, and independently cross-checked high-risk declarations. Delegated primary reads are attributed in per-entry findings and supplement files."
        },
        "limits": ["No new Lean compiler or kernel replay is claimed by this batch.", "Source-reviewed means the definition and its stated limitations are supported; it does not certify every referenced model as standard, every theorem as physically applicable, or every numerical benchmark as independently verified.", "Moreva benchmark-input provenance remains unresolved and is explicitly stated in the affected entries. Immirzi calibration and Szilard model inputs retain their specified theoretical/conditional scope.", "The 19 source findings include false comments, mathematical-model mismatches and already documented API limitations; they are not 19 newly repaired Lean defects.", "No deployment, publication, canonical glossary edit or generated-data update was performed by this worker."]
    },
    "validation": {"command": "python3 META/glossary-source-verification-2026-10-11/batches/math/build_manifest.py", "result": "PASS", "overlay_entry_count": 624, "structural_errors": 0, "local_source_hash_mismatches": 0, "missing_receipts": 0},
    "source_findings": {"path": "source-findings.json", "sha256": sha((HERE / "source-findings.json").read_bytes())},
    "receipts": [{"id": id, "path": f"entries/{id}.json", "sha256": sha((HERE / "entries" / f"{id}.json").read_bytes())} for id in sorted(receipts)],
    "sources": [source_inventory[k] for k in sorted(source_inventory)],
}
(HERE / "review-manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
print(json.dumps(manifest["counts"], sort_keys=True))

#!/usr/bin/env python3
"""Reproduce this audit's exact probes and source/ledger integrity checks.

No network, Lean, lifecycle, registry mutation, or writes outside this directory.
Use --write to replace the local validation.json receipt. Enumeration is not a
formal proof of the proposed universal mathematical statement.
"""

import argparse
from fractions import Fraction as F
import hashlib
import itertools
import json
from pathlib import Path
import subprocess


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SCOPE = HERE.relative_to(ROOT).as_posix()
BASE = "b081eccee6a7c244c355dc8c832e99184b5d12cb"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def visibility(rows):
    """Rows are (p, X, Y, q); phase/detector bridge remains a separate premise."""
    require(sum(p for p, _, _, _ in rows) == 1, "weights must sum to one")
    for p, x, y, q in rows:
        require(p >= 0 and x >= 0 and y >= 0 and 0 <= q <= 1, "invalid model input")
    a = sum(p * (x + y) ** 2 for p, x, y, _ in rows)
    b = sum(p * x * y * q for p, x, y, q in rows)
    require(a > 0, "positive baseline required")
    d = a / 4
    c = d - b / 2
    v = 1 - c / d
    require(v == 2 * b / a, "visibility ratio algebra")
    require(0 <= b and 4 * b <= a and 0 <= v <= F(1, 2), "restricted ceiling")
    return v


def phase_probe(phases):
    """Exact (cos,sin) pairs for cardinal phases, equal weight, X=Y=q=1."""
    n = len(phases)
    mean = [sum(z[k] for z in phases) / n for k in (0, 1)]
    moment2 = [sum(c*c-s*s for c, s in phases) / n,
               sum(2*c*s for c, s in phases) / n]
    coincidence = sum((1+c)*(1-c) for c, _ in phases) / n
    return {"first_moment": list(map(str, mean)),
            "second_moment": list(map(str, moment2)),
            "coincidence": str(coincidence), "baseline": "1",
            "visibility": str(1-coincidence)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    manifest = json.loads((HERE / "source-manifest.json").read_text())
    ledger = json.loads((HERE / "ledger.json").read_text())
    retrieval = json.loads((HERE / "source-retrieval.json").read_text())
    require(manifest["source_commit"] == ledger["source_commit"] == BASE, "base mismatch")
    require(git("cat-file", "-t", BASE).strip() == b"commit", "base is not a commit")
    for row in manifest["files"]:
        data = (ROOT / row["path"]).read_bytes()
        pinned = git("show", BASE + ":" + row["path"])
        require(data == pinned, "reviewed source changed: " + row["path"])
        require(len(data) == row["bytes"], "source size mismatch")
        require(hashlib.sha256(data).hexdigest() == row["sha256"], "source hash mismatch")
        require(git("rev-parse", BASE + ":" + row["path"]).decode().strip() == row["git_blob"],
                "source blob mismatch")
    source_ids = {s["id"] for s in ledger["sources"]}
    claim_ids = {c["id"] for c in ledger["claims"]}
    require(len(source_ids) == len(ledger["sources"]), "duplicate sources")
    require(len(claim_ids) == len(ledger["claims"]), "duplicate claims")
    require(len({f["id"] for f in ledger["findings"]}) == len(ledger["findings"]),
            "duplicate findings")
    pinned_paths = {p["path"] for p in manifest["files"]}
    for claim in ledger["claims"]:
        require(claim["path"] in pinned_paths, "unhashed claim source")
        require(set(claim["source_ids"]) <= source_ids, "unknown claim primary source")
        lines = (ROOT / claim["path"]).read_text().splitlines()
        lo, hi = claim["lines"]
        require(1 <= lo <= hi <= len(lines), "invalid source locator")
        for declaration in claim["declarations"]:
            require(any(declaration in line for line in lines[lo-1:hi]),
                    "declaration outside locator: " + declaration)
    for finding in ledger["findings"]:
        require(set(finding["claim_ids"]) <= claim_ids, "unknown finding claim")
    receipts = {r["id"]: r for r in retrieval["receipts"]}
    require(receipts["crossref_modern"]["status"] == 404 and
            receipts["doi_modern"]["status"] == 404, "missing failed DOI evidence")
    for name in ("hong1987", "somaschi2016", "sadana2019", "branczyk2017"):
        require(receipts[name]["status"] == 200, "missing primary retrieval")
        require(len(receipts[name]["sha256"]) == 64, "missing primary content hash")

    grid = [F(0), F(1, 4), F(1, 2), F(1), F(2), F(4)]
    overlaps = [F(0), F(1, 4), F(1, 2), F(3, 4), F(1)]
    cases = list(itertools.product(grid, grid, overlaps))
    identity_cases = 0
    for x, y, q in cases:
        lhs = (x+y)**2 - 4*x*y*q
        rhs = (x-y)**2 + 4*x*y*(1-q)
        require(lhs == rhs and rhs >= 0, "polynomial nonnegative identity")
        identity_cases += 1
    positive_cases = [v for v in cases if v[0]+v[1] > 0]
    for x, y, q in positive_cases:
        visibility([(F(1), x, y, q)])
    mixture_count = 0
    for left, right in itertools.product(positive_cases, repeat=2):
        visibility([(F(1, 3), *left), (F(2, 3), *right)])
        mixture_count += 1
    controls = {
        "equal_energy_full_overlap": str(visibility([(F(1), F(1), F(1), F(1))])),
        "unequal_energy_full_overlap": str(visibility([(F(1), F(1), F(4), F(1))])),
        "no_overlap": str(visibility([(F(1), F(1), F(1), F(0))])),
    }
    require(controls == {"equal_energy_full_overlap": "1/2",
                         "unequal_energy_full_overlap": "8/25", "no_overlap": "0"},
            "unexpected control result")
    invalid = {
        "zero_baseline": [(F(1), F(0), F(0), F(1))],
        "overlap_exceeds_one": [(F(1), F(1), F(1), F(2))],
        "negative_weight": [(F(-1), F(1), F(1), F(1)), (F(2), F(1), F(1), F(1))],
        "unnormalized_weights": [(F(2), F(1), F(1), F(1))],
        "negative_energy": [(F(1), F(-1), F(2), F(1))],
    }
    rejected = {}
    for name, rows in invalid.items():
        try:
            visibility(rows)
        except ValueError as error:
            rejected[name] = str(error)
        else:
            raise ValueError("invalid input accepted: " + name)
    e0, e90, e180, e270 = (F(1),F(0)), (F(0),F(1)), (F(-1),F(0)), (F(0),F(-1))
    phases = {"0_pi": phase_probe([e0, e180]),
              "quadrature": phase_probe([e90, e270]),
              "four_cardinal": phase_probe([e0, e90, e180, e270])}
    require(phases["0_pi"]["first_moment"] == ["0", "0"] and
            phases["0_pi"]["visibility"] == "1", "classical counterexample failed")
    require(phases["quadrature"]["visibility"] == "0", "quadrature control failed")
    require(phases["four_cardinal"]["second_moment"] == ["0", "0"] and
            phases["four_cardinal"]["visibility"] == "1/2", "isotropic control failed")
    intervals = {"hong_record": [F(83,100)-F(5,100), F(83,100)+F(5,100)],
                 "modern_record": [F(99,100)-F(1,100), F(99,100)+F(1,100)],
                 "somaschi_corrected": [F(9956,10000)-F(45,10000),
                                        F(9956,10000)+F(45,10000)],
                 "somaschi_uncorrected": [F(989,1000)-F(4,1000), F(989,1000)+F(4,1000)]}
    require(intervals["hong_record"] == [F(78,100), F(88,100)], "Hong interval arithmetic")
    require(intervals["modern_record"] == [F(98,100), F(1)], "modern interval arithmetic")
    require(intervals["somaschi_corrected"] == [F(9911,10000), F(10001,10000)],
            "Somaschi interval arithmetic")
    require(intervals["somaschi_corrected"][1]-1 == F(1,10000), "upper exceedance")
    changed = set(git("diff", "--name-only", BASE).decode().splitlines())
    changed.update(git("ls-files", "--others", "--exclude-standard").decode().splitlines())
    require(all(p.startswith(SCOPE + "/") for p in changed), "change outside scope")
    subprocess.run(["git", "diff", "--check"], cwd=ROOT, check=True)
    compile((HERE / "checks.py").read_text(), "checks.py", "exec")
    artifacts = {}
    for path in sorted(HERE.iterdir()):
        if path.is_file() and path.name != "validation.json":
            artifacts[path.name] = hashlib.sha256(path.read_bytes()).hexdigest()
    result = {"schema_version": 1, "audit_id": HERE.name, "source_commit": BASE,
              "status": "passed", "command": "python3 " + SCOPE + "/checks.py --write",
              "source_hashes_verified": len(manifest["files"]),
              "claims_checked": len(ledger["claims"]), "findings_checked": len(ledger["findings"]),
              "polynomial_identity_cases": identity_cases,
              "single_model_cases": len(positive_cases), "two_component_mixtures": mixture_count,
              "controls": controls, "rejected_inputs": rejected, "phase_counterexamples": phases,
              "intervals": {k: list(map(str,v)) for k,v in intervals.items()},
              "scope_check": "passed", "whitespace_check": "passed",
              "artifact_sha256": artifacts,
              "new_lean_kernel_replay": False, "network_requests_in_check": False,
              "limits": ["Exact enumeration is not a universal formal proof.",
                         "Primary source receipts are historical retrieval evidence; URLs may change.",
                         "No independent experimental calibration or physical bridge is certified."]}
    output = json.dumps(result, indent=2) + "\n"
    if args.write:
        (HERE / "validation.json").write_text(output)
    print(output, end="")


if __name__ == "__main__":
    main()

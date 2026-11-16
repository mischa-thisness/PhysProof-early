#!/usr/bin/env python3
"""Measure the glossary coverage checker at the base revision in a full tree.

Why: the worker worktree is a sparse checkout without META/. The checker
reads review receipts and source snapshots under META/, so a run there adds
thousands of invalid-review-evidence errors that do not exist at base. This
script rebuilds a clean tree of BASE (every top-level path except META/,
plus every META/ file that the glossary data references, followed to a
fixpoint through the referenced receipts), runs BASE's own checker there,
and also runs it in the sparse worktree to quantify the artefact.

Usage (from the worktree root; read-only towards the repository):
  python3 -I META/claude-glossary-review-quantum-gravity-2026-11-15/measure_checker_base.py EXTRACT_DIR [--write]

EXTRACT_DIR must not exist or be empty; it is left in place for inspection.
Without --write it compares the fresh measurement with the committed
checker-findings-base.json (ignoring nothing) and exits 1 on any difference.
"""
from __future__ import annotations

import io
import json
import subprocess
import sys
import tarfile
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
WT = HERE.parents[1]
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
OUT = HERE / "checker-findings-base.json"
SHARD_PREFIXES = ("PhysProof/Physics/Quantum/", "PhysProof/Physics/Gravity")
CHECKER = "scripts/check-glossary-coverage.py"


def git(*args: str) -> bytes:
    return subprocess.run(["git", "-C", str(WT), *args], check=True, capture_output=True).stdout


def extract(paths: list[str], dest: Path) -> None:
    raw = git("archive", "--format=tar", BASE, "--", *paths)
    with tarfile.open(fileobj=io.BytesIO(raw)) as tar:
        tar.extractall(dest, filter="data")


def meta_refs(value, out: set[str]) -> None:
    if isinstance(value, str):
        if value.startswith("META/"):
            out.add(value.split("#")[0])
    elif isinstance(value, dict):
        for v in value.values():
            meta_refs(v, out)
    elif isinstance(value, list):
        for v in value:
            meta_refs(v, out)


def run_checker(root: Path) -> dict:
    proc = subprocess.run([sys.executable, "-I", str(root / CHECKER), "--json"], cwd=root,
                          capture_output=True, text=True, timeout=900)
    if proc.returncode != 0:
        raise SystemExit(f"checker failed in {root}: {proc.stderr[-2000:]}")
    return json.loads(proc.stdout)


def summarize(a: dict) -> dict:
    return {
        "hard_findings": a["hard_findings"],
        "advisory_findings": a["advisory_findings"],
        "structural_errors": len(a["structural"]["errors"]),
        "coverage_errors": len(a["coverage"]["errors"]),
        "missing_ui_links": len(a["missing_ui_links"]),
        "generated_id_drift": len(a["generated_id_drift"]),
    }


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__, file=sys.stderr)
        return 2
    dest = Path(argv[1]).resolve()
    if dest.exists() and any(dest.iterdir()):
        raise SystemExit(f"{dest} is not empty")
    dest.mkdir(parents=True, exist_ok=True)
    tops = [t for t in git("ls-tree", "--name-only", BASE).decode().split("\n") if t and t != "META"]
    extract(tops, dest)
    base_meta = set(git("ls-tree", "-r", "--name-only", BASE, "META").decode().split("\n")) - {""}
    wanted: set[str] = set()
    for f in ("dashboard/src/data/glossary-entries.json", "dashboard/src/data/glossary-coverage.json"):
        meta_refs(json.loads((dest / f).read_text()), wanted)
    have: set[str] = set()
    rounds = 0
    while True:
        new = sorted((wanted & base_meta) - have)
        if not new:
            break
        rounds += 1
        extract(new, dest)
        have |= set(new)
        for p in new:
            if p.endswith(".json"):
                try:
                    meta_refs(json.loads((dest / p).read_text()), wanted)
                except ValueError:
                    pass
    full = run_checker(dest)
    sparse = run_checker(WT)
    if full["coverage"]["errors"] != sparse["coverage"]["errors"]:
        raise SystemExit("coverage errors differ between the full base tree and the sparse worktree")
    artefact = Counter()
    for e in sparse["structural"]["errors"]:
        d = e.get("detail", "")
        artefact[f"{e.get('code')}: {d.split(': ')[0] if isinstance(d, str) else d}"] += 1
    shard = [e for e in full["coverage"]["errors"]
             if isinstance(e.get("detail"), str) and e["detail"].startswith(SHARD_PREFIXES)]
    doc = {
        "command": f"python3 {CHECKER} --json",
        "revision": BASE,
        "note": ("Trimmed snapshot: totals plus only the findings in this shard. Measured by "
                 "measure_checker_base.py in a clean tree of the base revision (git archive of "
                 "every top-level path except META/, plus every META/ file the glossary data "
                 "references, followed to a fixpoint) with the base revision's own checker. The "
                 "same totals and coverage-error list were reproduced read-only in the main "
                 "checkout at the same revision."),
        "hard_findings": full["hard_findings"],
        "hard_findings_measured_in": "full tree of base revision (META/ references present)",
        "advisory_findings": full["advisory_findings"],
        "structural_error_total": len(full["structural"]["errors"]),
        "coverage_error_total": len(full["coverage"]["errors"]),
        "coverage_error_codes": dict(sorted(Counter(e["code"] for e in full["coverage"]["errors"]).items())),
        "missing_ui_links": len(full["missing_ui_links"]),
        "generated_id_drift": len(full["generated_id_drift"]),
        "glossary_entries": full["glossary_entries"],
        "input_sha256": full["input_sha256"],
        "meta_files_extracted": len(have),
        "meta_reference_rounds": rounds,
        "sparse_worktree_artefact": {
            "explanation": ("The worker worktree is a sparse checkout without META/. Run there, "
                            "the checker cannot read the review receipts and source snapshots "
                            "under META/ and reports extra invalid-review-evidence structural "
                            "errors. These are a property of the checkout, not of the base "
                            "revision; the coverage errors are identical in both runs."),
            "hard_findings": sparse["hard_findings"],
            "advisory_findings": sparse["advisory_findings"],
            "structural_errors": len(sparse["structural"]["errors"]),
            "structural_error_breakdown": dict(sorted(artefact.items(), key=lambda kv: (-kv[1], kv[0]))),
            "coverage_errors": len(sparse["coverage"]["errors"]),
            "coverage_errors_identical_to_full_tree": True,
        },
        "shard_findings": [{"code": e["code"], "detail": e["detail"]} for e in shard],
    }
    if "--write" in argv[2:]:
        OUT.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n")
        print(json.dumps({k: doc[k] for k in ("hard_findings", "structural_error_total", "coverage_error_total")}))
        return 0
    committed = json.loads(OUT.read_text())
    same = committed == doc
    print("committed snapshot matches fresh measurement:", same,
          "| full:", summarize(full), "| sparse:", summarize(sparse))
    return 0 if same else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))

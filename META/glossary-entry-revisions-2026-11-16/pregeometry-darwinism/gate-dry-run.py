#!/usr/bin/env python3
"""Integration dry run: the repository's glossary gate, semantic check and generator on a
BASE snapshot, before and after the six revised rows are merged.

Run from the worktree root (the scratch root must be untracked and is deleted first):
  python3 META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism/gate-dry-run.py \
      .scratch-work/gate-root

The snapshot is `git archive BASE` of PhysProof, Papers, docs, dashboard, scripts, the
top-level files, and every META file that a BASE glossary row names as a review receipt
or source. The merged copy replaces the six rows in place and adds this package. All
three tools run with the snapshot as their repository root (they locate it from their own
file path). Writes gate-dry-run.json beside this script.
"""
from __future__ import annotations

import io
import json
import shutil
import subprocess
import sys
import tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent.parent
PKG_REL = "META/glossary-entry-revisions-2026-11-16/pregeometry-darwinism"
BASE = "d1e7780fc2626629b561abfc788240c4de5af4c3"
IDS = ["myrheim-meyer-dimension", "sprinkling", "tensor-network", "quantum-discord",
       "spectrum-broadcast-structure", "holographic-entropy"]


def git(*args: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), *args], check=True, capture_output=True).stdout


def build_root(root: Path) -> int:
    rows = json.loads(git("show", f"{BASE}:dashboard/src/data/glossary-entries.json"))
    meta = set()
    for e in rows:
        r = e.get("review") or {}
        if isinstance(r.get("receipt"), dict):
            meta.add(r["receipt"]["path"])
        for p in [s["path"] for s in r.get("source_snapshots") or []] + [r.get("source")] + list(r.get("sources") or []) \
                + list(e.get("source_references") or []):
            if isinstance(p, str) and p.startswith("META/"):
                meta.add(p)
    meta = sorted(p for p in meta if subprocess.run(["git", "-C", str(WORKTREE), "cat-file", "-e", f"{BASE}:{p}"],
                                                    capture_output=True).returncode == 0)
    top = [line.split("\t", 1)[1] for line in git("ls-tree", BASE).decode().splitlines() if " blob " in line]
    data = git("archive", BASE, "PhysProof", "Papers", "docs", "dashboard", "scripts", *top, *meta)
    with tarfile.open(fileobj=io.BytesIO(data)) as tar:
        tar.extractall(root, filter="data")
    return len(meta)


def run(root: Path, *args: str) -> tuple[int, str]:
    p = subprocess.run([sys.executable, *args], cwd=root, capture_output=True, text=True, timeout=600)
    return p.returncode, (p.stdout + p.stderr)


def gate_json(root: Path) -> dict:
    code, out = run(root, "scripts/check-glossary-coverage.py", "--json")
    return json.loads(out[out.index("{"):])


def main() -> int:
    root = (WORKTREE / sys.argv[1]).resolve()
    if WORKTREE.resolve() not in root.parents or not str(root.relative_to(WORKTREE.resolve())).startswith(".scratch-work/"):
        sys.exit("scratch root must live under .scratch-work/ in this worktree")
    shutil.rmtree(root, ignore_errors=True)
    root.mkdir(parents=True)
    meta_files = build_root(root)
    result = {"base": BASE, "meta_files_copied": meta_files, "runs": {}}
    for phase in ("baseline", "merged"):
        if phase == "merged":
            dst = root / PKG_REL
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copytree(HERE, dst, ignore=shutil.ignore_patterns("__pycache__"))
            path = root / "dashboard/src/data/glossary-entries.json"
            rows = json.loads(path.read_text())
            new = {i: json.loads((HERE / "entries" / f"{i}.json").read_text()) for i in IDS}
            assert sum(r["id"] in new for r in rows) == len(IDS)
            path.write_text(json.dumps([new.get(r["id"], r) for r in rows], indent=1, ensure_ascii=False) + "\n")
        gcode, gout = run(root, "scripts/check-glossary-coverage.py", "--gate", "--summary")
        g = gate_json(root)
        s = g["structural"]
        row = {"gate_exit": gcode, "gate_summary": gout.strip().splitlines()[-1],
               "hard_findings": g["hard_findings"], "advisory_findings": g["advisory_findings"],
               "evidence_bound_reviews": s["evidence_bound_reviews"],
               "stale_reviews": len(s["stale_reviews"]), "pending_source_verification": len(s["pending_source_verification"]),
               "these_ids_stale": sorted(set(s["stale_reviews"]) & set(IDS)),
               "these_ids_pending": sorted(set(s["pending_source_verification"]) & set(IDS)),
               "_stale_set": sorted(s["stale_reviews"])}
        if phase == "merged":
            scode, sout = run(root, "scripts/check-glossary-semantic.py")
            bcode, bout = run(root, "scripts/build-glossary.py")
            doc = (root / "docs/generated/dashboard-glossary.md").read_text()
            labels = {}
            for i in IDS:
                block = doc.split("{#" + i + "}", 1)[1].split("\n## ", 1)[0]
                labels[i] = next((line[:60] for line in block.splitlines() if line.startswith("Source reviewed")), None)
            row.update({"semantic_exit": scode, "semantic_tail": sout.strip().splitlines()[-1],
                        "build_exit": bcode, "build_tail": bout.strip().splitlines()[-1], "generated_review_labels": labels})
        result["runs"][phase] = row
    b, m = result["runs"]["baseline"], result["runs"]["merged"]
    result["other_rows_status_changed"] = sorted((set(b.pop("_stale_set")) ^ set(m.pop("_stale_set"))) - set(IDS))
    result["ok"] = (m["gate_exit"] == 0 and m["hard_findings"] == 0 and not m["these_ids_stale"]
                    and not m["these_ids_pending"] and m.get("semantic_exit") == 0 and m.get("build_exit") == 0
                    and not result["other_rows_status_changed"]
                    and all(v and v.startswith("Source reviewed 2026-11-18") for v in m["generated_review_labels"].values()))
    (HERE / "gate-dry-run.json").write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps(result, indent=1, ensure_ascii=False))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())

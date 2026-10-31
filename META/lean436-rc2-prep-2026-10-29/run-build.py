#!/usr/bin/env python3
"""Capture a source-stable private-cache wrapper build; not kernel certification."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time

evidence = Path(__file__).resolve().parent
root = evidence.parents[1]
name, *targets = sys.argv[1:]
if not name or Path(name).name != name:
    raise SystemExit("Supply a simple unused receipt name followed by optional targets")
log_path = evidence / f"{name}.log"
receipt_path = evidence / f"{name}.json"
if log_path.exists() or receipt_path.exists():
    raise SystemExit("Refusing to overwrite a prior build attempt")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def git(*args, cwd=root):
    return subprocess.check_output(["git", *args], cwd=cwd, text=True).strip()


def snapshot():
    paths = list((root / "PhysProof").rglob("*.lean"))
    paths += [root / p for p in ("PhysProof.lean", "lean-toolchain", "lakefile.toml",
                                "lake-manifest.json", "scripts/lake-build.sh")]
    packages = json.loads((root / "lake-manifest.json").read_text())["packages"]
    dependencies = []
    for package in packages:
        path = root / ".lake/packages" / package["name"]
        revision = git("rev-parse", "HEAD", cwd=path)
        dirty = git("status", "--porcelain", "--untracked-files=all", cwd=path)
        dependencies.append({"name": package["name"], "pinned": package["rev"],
                             "actual": revision, "dirty": dirty})
    return {"head": git("rev-parse", "HEAD"),
            "inputs": {str(p.relative_to(root)): sha(p) for p in sorted(paths)},
            "dependencies": dependencies}


before = snapshot()
if any(d["actual"] != d["pinned"] or d["dirty"] for d in before["dependencies"]):
    raise SystemExit("Dependency sources must be clean at their exact manifest revisions")
command = ["taskset", "-c", "2,3", "bash", "scripts/lake-build.sh", *targets]
env = os.environ | {"LAKE_NO_EMIT": "1", "LAKE_QUIET": "1", "LEAN_NUM_THREADS": "2",
                    "PHYSPROOF_AGENT": "Codex RC2 preparation coordinator",
                    "PHYSPROOF_INVESTIGATION_ID": "lean436-rc2-prep-2026-10-29",
                    "LAKE_BUILD_LOG": str(evidence / f"{name}-wrapper.log")}
env.pop("PHYSPROOF_SESSION_ID", None)
started_at = datetime.datetime.now(datetime.timezone.utc).isoformat()
started = time.monotonic()
with log_path.open("x") as log:
    result = subprocess.run(command, cwd=root, env=env, stdout=log, stderr=subprocess.STDOUT)
after = snapshot()
receipt = {"scope": "Local wrapper build using private reused and official dependency artifacts",
           "cwd": str(root), "command": command, "targets": targets,
           "started_at": started_at,
           "finished_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
           "elapsed_seconds": round(time.monotonic() - started, 3),
           "exit_code": result.returncode, "inputs_unchanged": before == after,
           "before": before, "after": after, "log_sha256": sha(log_path)}
with receipt_path.open("x") as out:
    json.dump(receipt, out, indent=2)
    out.write("\n")
print(json.dumps({k: receipt[k] for k in ("exit_code", "inputs_unchanged", "elapsed_seconds")}))
raise SystemExit(result.returncode if before == after else 99)

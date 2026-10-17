#!/usr/bin/env python3
"""Read-only fixed-submission audit. Save stdout as a new dated observation."""
import datetime
import gzip
import hashlib
import json
from pathlib import Path
import subprocess

BASE = "5dd1fec875bca46e4a78c1936f4999d69168072e"
LANES = {
    "fqhe-partition-noise": ("build-receipt.json", "final_source_hashes", "build-full-01.log.gz"),
    "neutron-gravity-phase": ("validation.json", "source_files", "build-05-full.log.gz"),
    "semiclassical-photon-counting": ("full-build-followup.json", "source_sha256", "full-build-06.log.gz"),
    "sorkin-detector-response": ("validation.json", "source_sha256", "build-final-full.log.gz"),
}


def run(cwd, *args):
    return subprocess.check_output(args, cwd=cwd)


def git(cwd, *args):
    return run(cwd, "git", *args)


def sha(data):
    return hashlib.sha256(data).hexdigest()


registry = json.loads(run(Path.cwd(), "python3", "scripts/coordination.py", "status"))
tasks = registry["tasks"]
if isinstance(tasks, list):
    tasks = {t["task"]: t for t in tasks}
records = []
all_source_paths = set()
for lane, (receipt_name, source_key, full_log_name) in LANES.items():
    task = lane + "-2026-10-17"
    row = tasks[task]
    assert row["state"] == "submitted", (task, row["state"])
    assert row["base"] == BASE
    cwd, head = Path(row["worktree"]), row["head"]
    assert git(cwd, "rev-parse", "HEAD").decode().strip() == head
    assert not git(cwd, "status", "--porcelain"), task + " has uncommitted changes"
    remote = git(cwd, "ls-remote", "origin", "refs/heads/" + row["branch"]).decode().split()[0]
    assert remote == head
    signatures = []
    for commit in git(cwd, "rev-list", BASE + ".." + head).decode().splitlines():
        check = subprocess.run(["git", "verify-commit", commit], cwd=cwd, capture_output=True)
        assert check.returncode == 0, (task, commit, "signature failed")
        signatures.append(commit)
    changed = git(cwd, "diff", "--name-only", BASE, head).decode().splitlines()
    assert all(any(f == s or f.startswith(s + "/") for s in row["scopes"]) for f in changed)
    lean_paths = [f for f in changed if f.endswith(".lean")]
    assert not all_source_paths.intersection(lean_paths), "Overlapping source paths"
    all_source_paths.update(lean_paths)
    evidence = []
    for entry in row["evidence"]:
        data = git(cwd, "show", head + ":" + entry["path"])
        assert sha(data) == entry["sha256"]
        assert data == (cwd / entry["path"]).read_bytes()
        assert entry["head"] == head
        evidence.append({"path": entry["path"], "sha256": entry["sha256"]})
    directory = "META/" + task + "/"
    receipt = json.loads(git(cwd, "show", head + ":" + directory + receipt_name))
    source_hashes = receipt[source_key]
    if source_key == "source_files":
        source_hashes = {f: v["sha256"] for f, v in source_hashes.items()}
    for f, expected in source_hashes.items():
        assert sha(git(cwd, "show", head + ":" + f)) == expected, (task, f)
    archived = git(cwd, "show", head + ":" + directory + full_log_name)
    raw_log = gzip.decompress(archived)
    assert b"Build completed successfully (9080 jobs)." in raw_log
    assert b"-- All linting checks passed!" in raw_log
    records.append({
        "task": task, "state_at_observation": row["state"], "head": head,
        "branch": row["branch"], "worktree": str(cwd), "base": BASE,
        "remote_matches": True, "clean_worktree": True,
        "verified_signed_commits": signatures, "owned_scope_only": True,
        "changed_lean_paths": lean_paths, "source_sha256": source_hashes,
        "registry_evidence": evidence,
        "full_build_log": directory + full_log_name,
        "full_build_gzip_sha256": sha(archived), "full_build_raw_sha256": sha(raw_log),
        "full_build": "PASS: 9080 jobs and root lint summary, incremental private cache",
    })

print(json.dumps({
    "observed_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
    "result": "PASS", "source_scopes_disjoint": True, "lanes": records,
    "limits": [
        "Read-only verification of four separately built submissions, not combined integration",
        "No fresh whole-environment kernel replay, hosted CI, publication or apparatus calibration",
        "Registry, branch and remote states are observations and may change after this receipt",
    ],
}, indent=2))

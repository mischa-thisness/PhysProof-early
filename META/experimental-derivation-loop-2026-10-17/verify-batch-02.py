#!/usr/bin/env python3
"""Read-only audit of this second batch's current fixed registry submissions."""
import datetime
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import tarfile

LANES = {
    "sorkin-ensemble-estimator": "1009a061d85b7de9e0a2eba192d5f32652cf825c",
    "photon-counting-background": "6fe3357cd14e9e33dbc41668ed5dd77afdf9c127",
    "canonical-feedback": "5dd1fec875bca46e4a78c1936f4999d69168072e",
    "ghz-fidelity-witness": "5dd1fec875bca46e4a78c1936f4999d69168072e",
}


def run(cwd, *args):
    return subprocess.check_output(args, cwd=cwd)


def git(cwd, *args):
    return run(cwd, "git", *args)


def sha(data):
    return hashlib.sha256(data).hexdigest()


registry = json.loads(run(Path.cwd(), "python3", "scripts/coordination.py", "status"))
tasks = {t["task"]: t for t in registry["tasks"]}
records = []
all_source_paths = set()
for lane, base in LANES.items():
    task = lane + "-2026-10-17"
    row = tasks[task]
    assert row["state"] == "submitted", (task, row["state"])
    assert row["base"] == base, task
    cwd, head = Path(row["worktree"]), row["head"]
    assert git(cwd, "rev-parse", "HEAD").decode().strip() == head
    assert not git(cwd, "status", "--porcelain"), task + " has uncommitted changes"
    remote = git(cwd, "ls-remote", "origin", "refs/heads/" + row["branch"]).decode().split()[0]
    assert remote == head
    signatures = []
    for commit in git(cwd, "rev-list", base + ".." + head).decode().splitlines():
        check = subprocess.run(["git", "verify-commit", commit], cwd=cwd, capture_output=True)
        assert check.returncode == 0, (task, commit, "signature failed")
        signatures.append(commit)
    changed = git(cwd, "diff", "--name-only", base, head).decode().splitlines()
    assert all(any(f == s or f.startswith(s + "/") for s in row["scopes"]) for f in changed)
    # Retained failed-attempt .lean snapshots under META are evidence, not
    # modules in the built source tree. They remain covered by the scope check.
    lean_paths = [f for f in changed if f.endswith(".lean") and
                  (f.startswith("PhysProof/") or f == "PhysProof.lean")]
    assert not all_source_paths.intersection(lean_paths), "Overlapping batch source paths"
    all_source_paths.update(lean_paths)
    evidence = []
    for entry in row["evidence"]:
        data = git(cwd, "show", head + ":" + entry["path"])
        assert sha(data) == entry["sha256"]
        assert data == (cwd / entry["path"]).read_bytes()
        assert entry["head"] == head
        evidence.append({"path": entry["path"], "sha256": entry["sha256"]})
    directory = "META/" + task + "/"
    receipt = json.loads(git(cwd, "show", head + ":" + directory + "validation.json"))
    source_hashes = receipt["source_sha256"]
    assert set(source_hashes) == set(lean_paths)
    for filename, expected in source_hashes.items():
        assert sha(git(cwd, "show", head + ":" + filename)) == expected, (task, filename)
    archives = []
    full_logs = []
    paths = git(cwd, "ls-tree", "-r", "--name-only", head, directory).decode().splitlines()
    for filename in paths:
        if not filename.endswith(".gz"):
            continue
        packed = git(cwd, "show", head + ":" + filename)
        archives.append({"path": filename, "sha256": sha(packed)})
        logs = []
        if filename.endswith(".tar.gz"):
            with tarfile.open(fileobj=io.BytesIO(packed), mode="r:gz") as archive:
                for member in archive.getmembers():
                    if member.isfile() and member.name.endswith(".log"):
                        logs.append((member.name, archive.extractfile(member).read()))
        elif filename.endswith(".log.gz"):
            logs.append((None, gzip.decompress(packed)))
        for member, raw in logs:
            completion = re.findall(rb"Build completed successfully \((\d+) jobs\)\.", raw)
            if completion and b"-- All linting checks passed!" in raw and b"PhysProof.lean:" in raw:
                full_logs.append({"archive": filename, "member": member,
                                  "raw_sha256": sha(raw), "jobs": int(completion[-1])})
    assert full_logs, (task, "no retained successful full root log")
    records.append({
        "task": task, "state_at_observation": row["state"], "head": head,
        "branch": row["branch"], "worktree": str(cwd), "base": base,
        "registry_dependencies": row["dependencies"],
        "remote_matches": True, "clean_worktree": True,
        "verified_signed_commits": signatures, "owned_scope_only": True,
        "changed_lean_paths": lean_paths, "source_sha256": source_hashes,
        "registry_evidence": evidence, "archives": archives, "full_logs": full_logs,
        "full_build": "PASS: retained full root log; incremental private cache",
    })

print(json.dumps({
    "observed_at_utc": datetime.datetime.now(datetime.UTC).isoformat(),
    "result": "PASS", "source_scopes_disjoint": True, "lanes": records,
    "limits": [
        "Four separately built submissions; combined integration remains unverified",
        "New standalone bridge imports are integration work, checked explicitly in targeted builds",
        "No fresh whole-environment kernel replay, hosted CI, publication or apparatus calibration",
        "Registry, branch and remote states are observations and may change after this receipt",
    ],
}, indent=2))

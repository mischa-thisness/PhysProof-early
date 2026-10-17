#!/usr/bin/env python3
"""Read-only audit of this fourth batch's current fixed registry submissions."""
import datetime
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import shlex
import sys
import tarfile

LANES = {
    "casimir-resonance": "d1d7beb7a16a9aa600d00af2b56832863a43916d",
    "page-wootters-conditioning": "d1d7beb7a16a9aa600d00af2b56832863a43916d",
    "metrology-optimal-phase": "5aec9778ee47590ecaa2292ae9c04258097fce77",
    "branching-state-fidelity": "fb5104bd273bf8963cfdf2a7aeea486ae4fd73ea",
}


def run(cwd, *args):
    return subprocess.check_output(args, cwd=cwd)


def git(cwd, *args):
    return run(cwd, "git", *args)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def validate_full_binding(receipt, validation, sources, source_text, archive_sha,
                          manifest, archived_logs):
    """Bind final source, frozen full invocation and the named retained log."""
    assert receipt["exit"] == 0 and receipt["source_frozen"] is True
    assert receipt["source_sha256"] == sources
    assert validation["source_sha256"] == sources
    assert validation["full_build"]["exit"] == 0
    command = receipt["command"]
    if isinstance(command, str):
        command = shlex.split(command)
    assert command[:2] == ["bash", "scripts/lake-build.sh"]
    assert "PhysProof" in command[2:], "full root target absent"
    modules = {p[:-5].replace("/", "."): p for p in sources}
    assert set(modules) <= set(command[2:]), "every new source needs an explicit full target"
    assert manifest["archive_sha256"] == archive_sha
    assert set(manifest["members"]) == set(archived_logs)
    for name, raw in archived_logs.items():
        assert sha(raw) == manifest["members"][name], ("archive member hash", name)
    attempt = validation["full_build"]["attempt"]
    name = attempt if attempt.endswith(".log") else attempt + ".log"
    assert name in archived_logs, ("named full log absent", name)
    raw = archived_logs[name]
    completion = re.findall(rb"Build completed successfully \((\d+) jobs\)\.", raw)
    assert completion and b"-- All linting checks passed!" in raw and b"PhysProof.lean:" in raw
    assert b"error: build failed" not in raw
    assert int(completion[-1]) == validation["full_build"]["jobs"]
    return {"member": name, "raw_sha256": sha(raw), "jobs": int(completion[-1]),
            "source_bound": True, "frozen_source": True, "explicit_targets_cover_sources": True}


def self_test():
    import copy
    sources = {"PhysProof/New.lean": "sourcehash"}
    texts = {"PhysProof/New.lean": "import Mathlib\n"}
    raw = b"PhysProof.lean:1:0: -- All linting checks passed!\nBuild completed successfully (3 jobs).\n"
    logs = {"full-final.log": raw, "historical.log": raw}
    manifest = {"archive_sha256": "archivehash", "members": {n: sha(v) for n, v in logs.items()}}
    receipt = {"exit": 0, "source_frozen": True, "source_sha256": sources,
               "command": ["bash", "scripts/lake-build.sh", "PhysProof", "PhysProof.New"]}
    validation = {"source_sha256": sources, "full_build": {"exit": 0, "attempt": "full-final", "jobs": 3}}
    def check(r, v, m, ls):
        return validate_full_binding(r, v, sources, texts, "archivehash", m, ls)
    check(receipt, validation, manifest, logs)
    rejected = []
    for kind in ["source_mismatch", "full_failed", "not_frozen", "wrong_named_log", "missing_target", "archive_hash", "member_hash", "job_count", "historical_success_only"]:
        r, v, m, ls = map(copy.deepcopy, [receipt, validation, manifest, logs])
        if kind == "source_mismatch": r["source_sha256"] = {"PhysProof/New.lean": "oldhash"}
        elif kind == "full_failed": r["exit"] = 1
        elif kind == "not_frozen": r["source_frozen"] = False
        elif kind == "wrong_named_log": v["full_build"]["attempt"] = "missing"
        elif kind == "missing_target": r["command"].remove("PhysProof.New")
        elif kind == "archive_hash": m["archive_sha256"] = "wrong"
        elif kind == "member_hash": m["members"]["full-final.log"] = "wrong"
        elif kind == "job_count": v["full_build"]["jobs"] = 4
        elif kind == "historical_success_only":
            ls["full-final.log"] = b"error: build failed\n"
            m["members"]["full-final.log"] = sha(ls["full-final.log"])
        try:
            check(r, v, m, ls)
        except AssertionError:
            rejected.append(kind)
        else:
            raise AssertionError("adversarial fixture accepted: " + kind)
    # A comment must never authorize treating an unbuilt module as covered.
    r = copy.deepcopy(receipt)
    v = copy.deepcopy(validation)
    rs = {"PhysProof/New.lean": "sourcehash", "PhysProof/Hidden.lean": "hiddenhash"}
    r["source_sha256"] = rs
    v["source_sha256"] = rs
    try:
        validate_full_binding(r, v, rs,
            {"PhysProof/New.lean": "/-\nimport PhysProof.Hidden\n-/\ndef a := 1", "PhysProof/Hidden.lean": ""},
            "archivehash", manifest, logs)
    except AssertionError:
        rejected.append("comment_import_false_coverage")
    else:
        raise AssertionError("commented import accepted as target coverage")
    print(json.dumps({"result": "PASS", "valid_fixture": True, "rejected": rejected}, indent=2))


if "--self-test" in sys.argv:
    self_test()
    sys.exit(0)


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
    full_receipt = json.loads(git(cwd, "show", head + ":" + directory + "full-build-receipt.json"))
    manifest = json.loads(git(cwd, "show", head + ":" + directory + "logs-manifest.json"))
    source_text = {p: git(cwd, "show", head + ":" + p).decode() for p in source_hashes}
    packed = git(cwd, "show", head + ":" + directory + "logs.tar.gz")
    archives.append({"path": directory + "logs.tar.gz", "sha256": sha(packed)})
    archived_logs = {}
    with tarfile.open(fileobj=io.BytesIO(packed), mode="r:gz") as archive:
        for member in archive.getmembers():
            assert member.isfile(), "unexpected archive entry"
            assert member.name not in archived_logs, "duplicate archive member"
            archived_logs[member.name] = archive.extractfile(member).read()
    bound = validate_full_binding(full_receipt, receipt, source_hashes, source_text,
                                  sha(packed), manifest, archived_logs)
    full_logs.append(dict(bound, archive=directory + "logs.tar.gz"))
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

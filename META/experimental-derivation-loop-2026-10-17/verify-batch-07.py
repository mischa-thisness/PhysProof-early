#!/usr/bin/env python3
"""Read-only audit of this seventh batch's current fixed registry submissions."""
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

LANES = {'page-wootters-two-time': '4146707f2b7e3c0435868c1a5ac41627a6825257', 'ab-phase-channel': 'c53b41d9e0a0df767486af8e42fd31fe3a31be07', 'metrology-confidence': '120fe955dbc9d5f239b7ddcaf9535d327f135714', 'qd-density-witness': 'a391c4ea24c8fb1200fdec6910a891fd1af4dc67'}

DEPENDENCIES = {
    'page-wootters-two-time': 'page-wootters-clock-povm-2026-10-17',
    'ab-phase-channel': 'ab-visibility-2026-10-17',
    'metrology-confidence': 'metrology-finite-sample-2026-10-17',
    'qd-density-witness': 'branching-state-cuts-2026-10-17',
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
    expected_args = {"PhysProof"} | set(modules)
    assert set(command[2:]) == expected_args and len(command[2:]) == len(expected_args), \
        "normal full invocation only: no preflight flags, arbitrary flags or duplicate targets"
    assert manifest["archive_sha256"] == archive_sha
    assert set(manifest["members"]) == set(archived_logs)
    for name, raw in archived_logs.items():
        assert sha(raw) == manifest["members"][name], ("archive member hash", name)
    attempt = validation["full_build"]["attempt"]
    name = attempt if attempt.endswith(".log") else attempt + ".log"
    assert name in archived_logs, ("named full log absent", name)
    raw = archived_logs[name]
    full = validation["full_build"]
    for redundant in (receipt, full):
        if "attempt" in redundant:
            a = redundant["attempt"]
            assert (a if a.endswith(".log") else a + ".log") == name, "conflicting attempt"
        if "log" in redundant:
            assert Path(redundant["log"]).name == name, "conflicting log"
        if "log_sha256" in redundant:
            assert redundant["log_sha256"] == sha(raw), "conflicting log hash"
        if "raw_log" in redundant:
            assert Path(redundant["raw_log"]).name == name, "conflicting raw log"
        if "raw_log_sha256" in redundant:
            assert redundant["raw_log_sha256"] == sha(raw), "conflicting raw log hash"
        if "command" in redundant:
            c = redundant["command"]
            if isinstance(c, str): c = shlex.split(c)
            assert c == command, "conflicting full command"
        if "source_frozen" in redundant:
            assert redundant["source_frozen"] is True, "conflicting frozen source"
        if "source_sha256" in redundant:
            assert redundant["source_sha256"] == sources, "conflicting full source hashes"
        if "source_after_sha256" in redundant:
            assert redundant["source_after_sha256"] == sources, "conflicting post-build source hashes"
        if "root_linter_errors" in redundant:
            assert redundant["root_linter_errors"] == 0, "conflicting root lint status"
    if name + ".exit" in archived_logs:
        assert archived_logs[name + ".exit"].strip() == b"0", "failed wrapper sidecar"
    if name + ".target" in archived_logs:
        assert shlex.split(archived_logs[name + ".target"].decode()) == command[2:], "conflicting target sidecar"
    completion = re.findall(rb"Build completed successfully \((\d+) jobs\)\.", raw)
    assert completion and b"-- All linting checks passed!" in raw and b"PhysProof.lean:" in raw
    assert b"error: build failed" not in raw
    assert int(completion[-1]) == full["jobs"]
    if "jobs" in receipt:
        assert receipt["jobs"] == int(completion[-1]), "conflicting receipt job count"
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
    # Redundant evidence must agree; an honest current log cannot mask a stale receipt.
    for kind in ["receipt_attempt", "receipt_log", "receipt_log_hash", "receipt_jobs",
                 "validation_command", "validation_frozen", "validation_sources",
                 "root_linter_status", "wrapper_exit_sidecar", "wrapper_target_sidecar",
                 "raw_log_name", "raw_log_hash", "post_build_sources"]:
        r, v, m, ls = map(copy.deepcopy, [receipt, validation, manifest, logs])
        if kind == "receipt_attempt": r["attempt"] = "historical"
        elif kind == "receipt_log": r["log"] = "historical.log"
        elif kind == "receipt_log_hash": r["log_sha256"] = "wrong"
        elif kind == "receipt_jobs": r["jobs"] = 2
        elif kind == "validation_command": v["full_build"]["command"] = ["bash", "scripts/lake-build.sh", "PhysProof"]
        elif kind == "validation_frozen": v["full_build"]["source_frozen"] = False
        elif kind == "validation_sources": v["full_build"]["source_sha256"] = {"PhysProof/New.lean": "oldhash"}
        elif kind == "root_linter_status": r["root_linter_errors"] = 1
        elif kind == "wrapper_exit_sidecar": ls["full-final.log.exit"] = b"1"
        elif kind == "wrapper_target_sidecar": ls["full-final.log.target"] = b"PhysProof"
        elif kind == "raw_log_name": r["raw_log"] = "historical.log"
        elif kind == "raw_log_hash": v["full_build"]["raw_log_sha256"] = "wrong"
        elif kind == "post_build_sources": r["source_after_sha256"] = {"PhysProof/New.lean": "oldhash"}
        m["members"] = {n: sha(b) for n, b in ls.items()}
        try:
            check(r, v, m, ls)
        except AssertionError:
            rejected.append(kind)
        else:
            raise AssertionError("inconsistent evidence accepted: " + kind)
    for kind, flag in [("no_build_preflight", "--no-build"), ("arbitrary_full_flag", "--unknown")]:
        r, v, m, ls = map(copy.deepcopy, [receipt, validation, manifest, logs])
        r["command"].insert(2, flag)
        try:
            check(r, v, m, ls)
        except AssertionError:
            rejected.append(kind)
        else:
            raise AssertionError("nonstandard full invocation accepted: " + kind)
    r, v, m, ls = map(copy.deepcopy, [receipt, validation, manifest, logs])
    r.update(attempt="full-final", log="full-final.log", log_sha256=sha(raw),
             raw_log="full-final.log", raw_log_sha256=sha(raw), source_after_sha256=sources,
             jobs=3, root_linter_errors=0)
    v["full_build"].update(command=r["command"], source_sha256=sources, source_frozen=True)
    ls.update({"full-final.log.exit": b"0", "full-final.log.target": b"PhysProof PhysProof.New"})
    m["members"] = {n: sha(b) for n, b in ls.items()}
    check(r, v, m, ls)
    print(json.dumps({"result": "PASS", "valid_fixture": True, "valid_redundant_evidence": True, "rejected": rejected}, indent=2))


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
    assert DEPENDENCIES[lane] in row["dependencies"], (task, "missing predecessor dependency")
    cwd, head = Path(row["worktree"]), row["head"]
    git(cwd, "merge-base", "--is-ancestor", base, head)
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
        "expected_dependency_verified": DEPENDENCIES[lane], "base_ancestor_verified": True,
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

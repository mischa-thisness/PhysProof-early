#!/usr/bin/env python3
"""Owner-authorized atomic transfer of one exact file from a shared claim.

This companion uses coordination.py's existing registry lock, owner checks,
schema validation and atomic save. It transfers a reservation, not source code:
the recipient may have a different committed baseline. Source preservation is
checked against a named retained Git ref. Other dirty files are left untouched.
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import time
import uuid


_spec = importlib.util.spec_from_file_location(
    "physproof_coordination_base", Path(__file__).with_name("coordination.py"))
c = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(c)


def split_file(registry, *, task, token, file, new_task, owner, worktree,
               branch, base, source_sha256, preserved_commit, preservation_ref,
               acknowledgment, ttl=1800):
    """Keep the original claim/token while moving one exact scope atomically.

    The owner acknowledges that writes to this file have stopped. This is a
    cooperative assertion, not identity authentication or a filesystem fence.
    All validation precedes the transaction's single atomic registry save.
    """
    actor = os.environ.get("PHYSPROOF_AGENT", "").strip()
    if not actor or not acknowledgment.strip():
        raise c.CoordinationError("An explicit actor and owner acknowledgment are required")
    caller = Path.cwd().resolve()
    if not caller.is_relative_to(registry.root):
        raise c.CoordinationError("Run the split from inside the recorded owner worktree")
    if not new_task.strip() or not owner.strip() or type(ttl) is not int or ttl < 1:
        raise c.CoordinationError("A new task, destination owner and positive integer ttl are required")
    relative = c.evidence_path(file)
    if relative != file:
        raise c.CoordinationError("Transfer one canonical exact file scope")
    if not re.fullmatch(r"[0-9a-f]{64}", source_sha256):
        raise c.CoordinationError("Source SHA-256 must be a full lowercase hash")
    if not c.object_id(base) or not c.object_id(preserved_commit):
        raise c.CoordinationError("Destination base and preserved commit must be full object IDs")
    if not preservation_ref.startswith(("refs/heads/", "refs/tags/")):
        raise c.CoordinationError("Preservation requires a retained named branch or tag ref")
    c.git(registry.root, "check-ref-format", preservation_ref)

    with registry.transaction() as db:
        source = registry.owned(db, task, token)
        if source["state"] != "active":
            raise c.CoordinationError("Only an active owner task may split a file; preserve submitted revisions")
        if new_task in db["tasks"]:
            raise c.CoordinationError("Destination task ID already exists")
        if relative not in source["scopes"]:
            raise c.CoordinationError("Split requires an exact file scope and at least one remaining scope")
        remaining = [p for p in source["scopes"] if p != relative]
        if not remaining:
            raise c.CoordinationError("Split must leave at least one scope in the original task")
        if any(c.overlaps(relative, p) for p in remaining):
            raise c.CoordinationError("Remaining source scopes still cover the transferred file")
        if any(c.overlaps(relative, p) for p in c.INTEGRATOR_PATHS):
            raise c.CoordinationError("Integrator-owned paths cannot be transferred by this worker command")
        for key, row in db["tasks"].items():
            if key != task and row["state"] != "released" and any(
                    c.overlaps(relative, p) for p in row["scopes"]):
                raise c.CoordinationError("Another claim covers the transferred file")

        destination, common = c.identity(worktree)
        if common != registry.common or destination == registry.root:
            raise c.CoordinationError("Destination must be another worktree of the same repository")
        source_head = c.git(registry.root, "rev-parse", "--verify", "HEAD^{commit}")

        def check_destination():
            if c.branch_identity(destination) != branch:
                raise c.CoordinationError("Destination branch differs from the explicitly named branch")
            if c.git(destination, "rev-parse", "--verify", "HEAD^{commit}") != base:
                raise c.CoordinationError("Destination HEAD differs from the explicitly pinned base")
            c.canonical_paths(destination, [relative])
            _, path = c.evidence_file(destination, relative)
            _, blob, committed = c.evidence_blob(destination, base, relative)
            if c.dirty_scope(destination, [relative]) or path.read_bytes() != committed:
                raise c.CoordinationError("Destination has uncommitted changes in the transferred file")
            return blob, hashlib.sha256(committed).hexdigest()

        def check_preservation():
            pinned = c.git(registry.root, "rev-parse", "--verify", preservation_ref + "^{commit}")
            if pinned != preserved_commit:
                raise c.CoordinationError("Preservation ref differs from the explicitly pinned commit")
            _, path = c.evidence_file(registry.root, relative)
            _, blob, committed = c.evidence_blob(registry.root, preserved_commit, relative)
            if (hashlib.sha256(path.read_bytes()).hexdigest() != source_sha256 or
                    hashlib.sha256(committed).hexdigest() != source_sha256):
                raise c.CoordinationError("Current source and preserved Git blob must match the expected SHA-256")
            return blob

        destination_blob, destination_sha = check_destination()
        preserved_blob = check_preservation()
        at = c.timestamp()
        event = dict(at=at, action="handoff", owner=source["owner"], worktree=source["worktree"],
                     transfer="single_file_split", source_task=task, destination_task=new_task,
                     file=relative, actor=actor, cwd=str(caller), acknowledgment=acknowledgment.strip(),
                     source_head=source_head, source_branch=source["branch"],
                     source_sha256=source_sha256,
                     preservation=dict(ref=preservation_ref, commit=preserved_commit, blob=preserved_blob),
                     destination_owner=owner, destination_worktree=str(destination),
                     destination_branch=branch, destination_base=base,
                     destination_blob=destination_blob, destination_sha256=destination_sha)
        child = dict(task=new_task, owner=owner, worktree=str(destination), branch=branch,
                     base=base, scopes=[relative], dependencies=[], session_id=None,
                     token=str(uuid.uuid4()), state="active", created_at=at, heartbeat_at=at,
                     expires_at=time.time() + ttl, history=[copy.deepcopy(event)], evidence=[])

        # Recheck source/destination identity immediately before changing the in-memory
        # registry. The lock serializes cooperating registry writers, not file writers.
        registry.owned(db, task, token)
        if c.git(registry.root, "rev-parse", "--verify", "HEAD^{commit}") != source_head:
            raise c.CoordinationError("Source HEAD changed during split validation")
        if check_preservation() != preserved_blob or check_destination() != (destination_blob, destination_sha):
            raise c.CoordinationError("Source or destination changed during split validation")
        source["scopes"] = remaining
        source["history"].append(event)
        db["tasks"][new_task] = child
        # The original token is retained and intentionally absent from the result.
        result = dict(source={k: copy.deepcopy(v) for k, v in source.items() if k != "token"},
                      destination=copy.deepcopy(child))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".", help="Recorded source owner worktree")
    parser.add_argument("--lock-timeout", type=float, default=10.0)
    for name in ("task", "token", "file", "new-task", "owner", "worktree", "branch", "base",
                 "source-sha256", "preserved-commit", "preservation-ref", "acknowledgment"):
        parser.add_argument("--" + name, required=True)
    parser.add_argument("--ttl", type=int, default=1800)
    args = vars(parser.parse_args())
    try:
        registry = c.Registry(args.pop("root"), lock_timeout=args.pop("lock_timeout"))
        result = split_file(registry, **args)
        print(json.dumps(result, indent=2))
        return 0
    except (c.CoordinationError, OSError) as exc:
        print(json.dumps({"error": str(exc)}))
        return 1


if __name__ == "__main__":
    raise SystemExit(main())

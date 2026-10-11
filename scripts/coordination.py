#!/usr/bin/env python3
"""Same-host, cooperative ownership for every PhysProof Git worktree.

The registry lives in the Git common directory, not a checkout. Expiration is
diagnostic: stale claims still reserve their paths. Tokens fence registry
updates, not arbitrary shell writes. This is not a distributed lock service.
"""
from __future__ import annotations

import argparse
from contextlib import contextmanager
from datetime import datetime, timezone
import fcntl
import hashlib
import json
import math
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile
import time
import uuid


class CoordinationError(Exception):
    pass


# Worker claims never grant authority over canonical integration inputs.
INTEGRATOR_PATHS = ("PhysProof.lean", ".sorry-db", ".proof-claims.json",
                    ".proposals.json", ".retrospective.json", "heartbeats.md")


def git(cwd, *args):
    p = subprocess.run(["git", "-C", str(cwd), *args], text=True,
                       capture_output=True, env={**os.environ, "GIT_OPTIONAL_LOCKS": "0"})
    if p.returncode:
        raise CoordinationError(p.stderr.strip() or "Git command failed")
    return p.stdout.strip()


def identity(cwd):
    root = Path(git(cwd, "rev-parse", "--show-toplevel")).resolve()
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir")).resolve()
    return root, common


def scope(raw):
    if not isinstance(raw, str):
        raise CoordinationError("Scope must be a string")
    p = PurePosixPath(raw)
    if (not raw or raw.startswith("/") or ".." in p.parts or
            ".git" in p.parts or any(c in raw for c in "*?[]\\\n\r")):
        raise CoordinationError("Scope must be a literal repository-relative path outside .git")
    value = p.as_posix().rstrip("/")
    if value in ("", "."):
        raise CoordinationError("Claim explicit files or directories, not the whole repository")
    return value


def overlaps(a, b):
    return a == b or a.startswith(b + "/") or b.startswith(a + "/")


def timestamp():
    return datetime.now(timezone.utc).isoformat()


def canonical_paths(root, paths):
    for path in paths:
        resolved = (root / path).resolve()
        if not resolved.is_relative_to(root) or resolved != root / path:
            raise CoordinationError("Scope contains a symlink alias or leaves the worktree")


def dirty_scope(root, paths):
    # `--` ends options but does not disable Git pathspec magic. A literal
    # filename such as `:(literal)new.lean` must mean that exact filename.
    return git(root, "--literal-pathspecs", "status", "--porcelain", "--", *paths)


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise CoordinationError("Duplicate registry key; preserve it and investigate")
        result[key] = value
    return result


def object_id(value):
    return isinstance(value, str) and re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", value)


def validate_disposition(event):
    """Validate the optional audit extension while retaining schema-1 readers."""
    if (event.get("action") != "release" or
            event.get("disposition") not in ("integrated", "recovered") or
            event.get("previous_state") not in ("active", "submitted") or
            not all(isinstance(event.get(k), str) and event[k].strip() for k in
                    ("actor", "actor_worktree", "actor_branch", "authorization")) or
            not Path(event["actor_worktree"]).is_absolute()):
        raise CoordinationError("Invalid disposition audit; preserve it and investigate")
    if event["disposition"] == "integrated":
        if (event["previous_state"] != "submitted" or
                not all(object_id(event.get(k)) for k in ("head", "tree", "origin_main"))):
            raise CoordinationError("Invalid integration audit; preserve it and investigate")
    else:
        if (not isinstance(event.get("reason"), str) or not event["reason"].strip() or
                not isinstance(event.get("evidence"), list) or not event["evidence"]):
            raise CoordinationError("Invalid recovery audit; preserve it and investigate")
        for receipt in event["evidence"]:
            if (not isinstance(receipt, dict) or
                    scope(receipt.get("path")) != receipt["path"] or
                    not isinstance(receipt.get("sha256"), str) or
                    not re.fullmatch(r"[0-9a-f]{64}", receipt["sha256"])):
                raise CoordinationError("Invalid recovery evidence; preserve it and investigate")


def validate(db):
    if (not isinstance(db, dict) or type(db.get("schema_version")) is not int or
            db["schema_version"] != 1 or not isinstance(db.get("tasks"), dict)):
        raise CoordinationError("Invalid coordination registry; preserve it and investigate")
    reservations = []
    for key, row in db["tasks"].items():
        if (not isinstance(key, str) or not key.strip() or
                not isinstance(row, dict) or row.get("task") != key or
                row.get("state") not in ("active", "submitted", "released") or
                not isinstance(row.get("scopes"), list) or not row["scopes"] or
                type(row.get("expires_at")) not in (int, float) or
                not math.isfinite(row["expires_at"]) or
                not all(isinstance(row.get(k), str) and row[k] for k in
                        ("token", "owner", "worktree", "base", "branch",
                         "created_at", "heartbeat_at")) or
                not isinstance(row.get("history"), list) or
                not isinstance(row.get("evidence"), list) or
                not isinstance(row.get("dependencies"), list) or
                (row.get("session_id") is not None and not isinstance(row["session_id"], str))):
            raise CoordinationError("Invalid task record; preserve it and investigate")
        if (not Path(row["worktree"]).is_absolute() or
                not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", row["base"])):
            raise CoordinationError("Invalid task worktree/base; preserve it and investigate")
        for item in row["scopes"]:
            if scope(item) != item:
                raise CoordinationError("Noncanonical scope in registry")
        for dep in row["dependencies"]:
            if not isinstance(dep, str) or dep not in db["tasks"] or dep == key:
                raise CoordinationError("Invalid task dependency; preserve it and investigate")
        for event in row["history"]:
            if (not isinstance(event, dict) or
                    event.get("action") not in ("renew", "release", "handoff", "submit") or
                    not all(isinstance(event.get(k), str) and event[k]
                            for k in ("at", "owner", "worktree"))):
                raise CoordinationError("Invalid task history; preserve it and investigate")
            if "disposition" in event:
                validate_disposition(event)
        if "disposition" in row:
            if (row["state"] != "released" or
                    row["disposition"] not in ("integrated", "recovered") or
                    not row["history"] or
                    row["history"][-1].get("disposition") != row["disposition"] or
                    not isinstance(row.get("released_at"), str) or not row["released_at"]):
                raise CoordinationError("Invalid terminal disposition; preserve it and investigate")
        elif any("disposition" in event for event in row["history"]):
            raise CoordinationError("Missing terminal disposition; preserve it and investigate")
        for evidence in row["evidence"]:
            if (not isinstance(evidence, dict) or
                    not isinstance(evidence.get("path"), str) or not evidence["path"] or
                    PurePosixPath(evidence["path"]).is_absolute() or
                    ".." in PurePosixPath(evidence["path"]).parts or
                    not isinstance(evidence.get("sha256"), str) or
                    not re.fullmatch(r"[0-9a-f]{64}", evidence["sha256"])):
                raise CoordinationError("Invalid submission evidence; preserve it and investigate")
        if row["state"] == "submitted" and (not row["evidence"] or not all(
                isinstance(row.get(k), str) and
                re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", row[k])
                for k in ("head", "tree"))):
            raise CoordinationError("Invalid submitted revision; preserve it and investigate")
        if row["state"] != "released":
            for previous in reservations:
                if any(overlaps(a, b) for a in row["scopes"] for b in previous["scopes"]):
                    raise CoordinationError("Overlapping registry claims; preserve it and investigate")
            reservations.append(row)


class Registry:
    def __init__(self, cwd):
        self.root, self.common = identity(cwd)
        self.directory = self.common / "physproof-coordination"

    @contextmanager
    def transaction(self, write=True):
        self.directory.mkdir(mode=0o700, exist_ok=True)
        with (self.directory / "registry.lock").open("a+") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX if write else fcntl.LOCK_SH)
            path = self.directory / "registry.json"
            try:
                db = (json.loads(path.read_text(), object_pairs_hook=unique_object)
                      if path.exists() else {"schema_version": 1, "tasks": {}})
            except (ValueError, OSError) as exc:
                raise CoordinationError(f"Cannot read registry: {exc}") from exc
            validate(db)
            yield db
            if write:
                validate(db)
                name = None
                try:
                    with tempfile.NamedTemporaryFile(mode="w", dir=self.directory, delete=False) as tmp:
                        name = tmp.name
                        json.dump(db, tmp, indent=2, sort_keys=True)
                        tmp.write("\n")
                        tmp.flush()
                        os.fsync(tmp.fileno())
                    os.replace(name, path)
                finally:
                    if name and os.path.exists(name):
                        os.unlink(name)

    def owned(self, db, task, token, fresh=False):
        row = db["tasks"].get(task)
        if not row:
            raise CoordinationError("Unknown task")
        if row["token"] != token:
            raise CoordinationError(f"Stale ownership token; current owner is {row['owner']} "
                                    f"on {row['branch']} in {row['worktree']}")
        if row["state"] == "released":
            raise CoordinationError("Task has been released")
        if Path(row["worktree"]).resolve() != self.root:
            raise CoordinationError("Run the owner operation from its recorded worktree")
        if git(self.root, "symbolic-ref", "--short", "HEAD") != row["branch"]:
            raise CoordinationError(f"Claim belongs to branch {row['branch']}; restore that branch "
                                    "before an owner operation")
        canonical_paths(self.root, row["scopes"])
        if fresh and row["expires_at"] <= time.time():
            raise CoordinationError("Claim is stale; its owner must renew before work or submission")
        return row

    def claim(self, task, owner, scopes, base="HEAD", session=None, dependencies=(), ttl=1800):
        if not task.strip() or not owner.strip() or ttl < 1:
            raise CoordinationError("Task, owner and positive ttl are required")
        paths = sorted(set(scope(s) for s in scopes))
        if any(overlaps(p, reserved) for p in paths for reserved in INTEGRATOR_PATHS):
            raise CoordinationError("Integrator-owned path: request this edit in the handoff")
        # Resolve symlink aliases before admitting ownership; out-of-tree paths
        # cannot be protected by this repository's registry.
        canonical_paths(self.root, paths)
        revision = git(self.root, "rev-parse", "--verify", f"{base}^{{commit}}")
        if revision != git(self.root, "rev-parse", "HEAD"):
            raise CoordinationError("Claim base must identify the current checkout HEAD")
        with self.transaction() as db:
            if task in db["tasks"]:
                raise CoordinationError("Task id already exists; renew it or use a new id")
            for dep in dependencies:
                if dep not in db["tasks"]:
                    raise CoordinationError(f"Unknown dependency: {dep}")
            for row in db["tasks"].values():
                if row["state"] != "released" and any(overlaps(a, b) for a in paths for b in row["scopes"]):
                    raise CoordinationError(f"Scope reserved by {row['task']} ({row['owner']}); stale claims also block")
            row = dict(task=task, owner=owner, worktree=str(self.root), base=revision,
                       branch=git(self.root, "symbolic-ref", "--short", "HEAD"),
                       scopes=paths, dependencies=list(dependencies), session_id=session,
                       token=str(uuid.uuid4()), state="active", created_at=timestamp(),
                       heartbeat_at=timestamp(), expires_at=time.time() + ttl, history=[], evidence=[])
            db["tasks"][task] = row
            return dict(row)

    def operation(self, command, task, token, ttl=1800, owner=None, worktree=None, evidence=()):
        with self.transaction(write=command != "check") as db:
            row = self.owned(db, task, token, fresh=command in ("check", "submit"))
            if command == "check":
                return {"task": task, "state": row["state"], "valid": True}
            event = {"at": timestamp(), "action": command, "owner": row["owner"], "worktree": row["worktree"]}
            if command == "renew":
                if ttl < 1:
                    raise CoordinationError("ttl must be positive")
                row.update(heartbeat_at=timestamp(), expires_at=time.time() + ttl)
            elif command == "release":
                row.update(state="released", released_at=timestamp())
            elif command == "handoff":
                if not owner or not owner.strip() or not worktree or ttl < 1:
                    raise CoordinationError("Handoff requires an owner, worktree and positive ttl")
                dest, common = identity(worktree)
                if common != self.common or dest == self.root:
                    raise CoordinationError("Handoff requires another worktree of this repository")
                old_head = git(self.root, "rev-parse", "HEAD")
                branches = git(self.root, "for-each-ref", "--contains", old_head,
                               "--format=%(refname)", "refs/remotes/origin/")
                if not branches:
                    raise CoordinationError("Push the owner tip to origin before handoff")
                dest_branch = git(dest, "symbolic-ref", "--short", "HEAD")
                if not dest_branch.startswith(("handoff/", "codex/handoff/", "claude/handoff/")):
                    raise CoordinationError("Use a named handoff/<seat>/<task> branch (vendor prefix optional)")
                if git(dest, "rev-parse", "HEAD") != old_head:
                    raise CoordinationError("Handoff destination must start at the owner's exact committed HEAD")
                canonical_paths(dest, row["scopes"])
                if dirty_scope(self.root, row["scopes"]):
                    raise CoordinationError("Commit owned changes before handoff")
                if dirty_scope(dest, row["scopes"]):
                    raise CoordinationError("Handoff destination has uncommitted changes in the owned scope")
                event.update(head=old_head, branch=row["branch"], destination_branch=dest_branch)
                row.update(owner=owner, worktree=str(dest), base=old_head, token=str(uuid.uuid4()),
                           branch=dest_branch, state="active", heartbeat_at=timestamp(), expires_at=time.time() + ttl)
            elif command == "submit":
                if not evidence:
                    raise CoordinationError("Submission requires validation evidence")
                if dirty_scope(self.root, row["scopes"]):
                    raise CoordinationError("Commit owned changes before submission")
                receipts = []
                for raw in evidence:
                    path = (self.root / raw).resolve()
                    if not path.is_relative_to(self.root) or not path.is_file():
                        raise CoordinationError("Evidence must be an existing file in this worktree")
                    receipts.append({"path": str(path.relative_to(self.root)),
                                     "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
                row.update(state="submitted", head=git(self.root, "rev-parse", "HEAD"),
                           tree=git(self.root, "rev-parse", "HEAD^{tree}"), evidence=receipts)
                event["head"] = row["head"]
            row["history"].append(event)
            return dict(row)

    def status(self):
        with self.transaction(write=False) as db:
            rows = []
            for value in db["tasks"].values():
                row = {k: v for k, v in value.items() if k != "token"}
                row["stale"] = row["state"] != "released" and row["expires_at"] <= time.time()
                rows.append(row)
            return {"schema_version": 1, "shared_directory": str(self.directory), "tasks": rows}

    def disposition(self, command, task, authorization, reason=None, evidence=()):
        """End a claim by an explicitly declared integrator, without its token.

        Role/actor/authorization are cooperative assertions, not an identity
        service. The caller must be designated by the user and fetch origin
        before integration; we record the exact local remote-tracking snapshot.
        """
        if command not in ("integrate", "recover"):
            raise CoordinationError("Unknown integrator disposition")
        actor = os.environ.get("PHYSPROOF_AGENT", "").strip()
        if os.environ.get("PHYSPROOF_COORDINATION_ROLE") != "integrator" or not actor:
            raise CoordinationError("Integrator disposition requires explicit "
                                    "PHYSPROOF_COORDINATION_ROLE=integrator and PHYSPROOF_AGENT")
        if not isinstance(authorization, str) or not authorization.strip():
            raise CoordinationError("An explicit integrator authorization reference is required")
        if command == "recover" and (not isinstance(reason, str) or not reason.strip() or not evidence):
            raise CoordinationError("Recovery requires a reason and audit evidence")
        with self.transaction() as db:
            row = db["tasks"].get(task)
            if not row:
                raise CoordinationError("Unknown task")
            if row["state"] == "released":
                raise CoordinationError("Task has already been released")
            kind = "integrated" if command == "integrate" else "recovered"
            # Keep action=release so older worktrees can still validate/read the
            # common registry. Additional fields retain the specific operation.
            event = dict(at=timestamp(), action="release", disposition=kind,
                         owner=row["owner"], worktree=row["worktree"],
                         previous_state=row["state"], actor=actor,
                         actor_worktree=str(self.root),
                         actor_branch=git(self.root, "symbolic-ref", "--short", "HEAD"),
                         authorization=authorization.strip())
            if command == "integrate":
                if row["state"] != "submitted":
                    raise CoordinationError("Integration requires a submitted claim")
                head = git(self.root, "rev-parse", "--verify", f"{row['head']}^{{commit}}")
                tree = git(self.root, "rev-parse", "--verify", f"{head}^{{tree}}")
                if head != row["head"] or tree != row["tree"]:
                    raise CoordinationError("Submitted head/tree does not match its Git objects")
                main = git(self.root, "rev-parse", "--verify", "refs/remotes/origin/main^{commit}")
                try:
                    git(self.root, "merge-base", "--is-ancestor", head, main)
                except CoordinationError as exc:
                    raise CoordinationError("Submitted head is not a verified ancestor of "
                                            "refs/remotes/origin/main; fetch and review the landing") from exc
                event.update(head=head, tree=tree, origin_main=main)
            else:
                receipts = []
                for raw in evidence:
                    relative = scope(raw)
                    canonical_paths(self.root, [relative])
                    path = self.root / relative
                    if not path.is_file():
                        raise CoordinationError("Recovery evidence must be an existing file in this worktree")
                    receipts.append(dict(path=relative, sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
                event.update(reason=reason.strip(), evidence=receipts)
            # No owner path/branch access: that is exactly what may have been
            # lost. No files, worktrees or refs are removed or rewritten.
            row.update(state="released", disposition=kind, released_at=event["at"],
                       token=str(uuid.uuid4()))
            row["history"].append(event)
            return {k: v for k, v in row.items() if k != "token"}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("status")
    p = sub.add_parser("claim")
    p.add_argument("--task", required=True)
    p.add_argument("--owner", required=True)
    p.add_argument("--scope", action="append", required=True)
    p.add_argument("--base", default="HEAD")
    p.add_argument("--session")
    p.add_argument("--dependency", action="append", default=[])
    p.add_argument("--ttl", type=int, default=1800)
    for command in ("renew", "check", "release", "submit", "handoff"):
        p = sub.add_parser(command)
        p.add_argument("--task", required=True)
        p.add_argument("--token", required=True)
        if command in ("renew", "handoff"):
            p.add_argument("--ttl", type=int, default=1800)
        if command == "handoff":
            p.add_argument("--owner", required=True)
            p.add_argument("--worktree", required=True)
        if command == "submit":
            p.add_argument("--evidence", action="append", required=True)
    for command in ("integrate", "recover"):
        p = sub.add_parser(command)
        p.add_argument("--task", required=True)
        p.add_argument("--authorization", required=True)
        if command == "recover":
            p.add_argument("--reason", required=True)
            p.add_argument("--evidence", action="append", required=True)
    args = parser.parse_args()
    try:
        registry = Registry(args.root)
        if args.command == "status":
            result = registry.status()
        elif args.command == "claim":
            result = registry.claim(args.task, args.owner, args.scope, args.base, args.session,
                                    args.dependency, args.ttl)
        elif args.command in ("integrate", "recover"):
            result = registry.disposition(args.command, args.task, args.authorization,
                                          reason=getattr(args, "reason", None),
                                          evidence=getattr(args, "evidence", ()))
        else:
            result = registry.operation(args.command, args.task, args.token,
                                        ttl=getattr(args, "ttl", 1800), owner=getattr(args, "owner", None),
                                        worktree=getattr(args, "worktree", None), evidence=getattr(args, "evidence", ()))
        print(json.dumps(result, indent=2))
        return 0
    except (CoordinationError, OSError) as exc:
        print(json.dumps({"error": str(exc)}))
        return 1


if __name__ == "__main__":
    raise SystemExit(main())

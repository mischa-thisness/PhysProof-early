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
import stat
import subprocess
import tempfile
import time
import uuid


class CoordinationError(Exception):
    pass


# Worker claims never grant authority over canonical integration inputs.
INTEGRATOR_PATHS = ("PhysProof.lean", ".sorry-db", ".proof-claims.json",
                    ".proposals.json", ".retrospective.json", "heartbeats.md")

# Seat branch prefixes and the owner words that name each seat
# (docs/COORDINATION.md, Seats). Checked only when a claim or handoff is
# written, so registry rows recorded before this rule stay readable.
SEATS = {"claude": ("claude",), "codex": ("codex",), "gemini": ("gemini", "antigravity")}
HANDOFF_PREFIXES = ("handoff/",) + tuple(f"{seat}/handoff/" for seat in SEATS)


def branch_seat(branch):
    """The seat a branch belongs to: its prefix, or <seat> in handoff/<seat>/<task>."""
    parts = branch.split("/")
    seat = parts[1] if parts[0] == "handoff" and len(parts) > 2 else parts[0]
    return seat if len(parts) > 1 and seat in SEATS else None


def owner_seat(owner):
    """The seat the owner text names first; owner text starts with its own seat."""
    text = owner.lower()
    hits = [(text.find(w), seat) for seat, words in SEATS.items() for w in words if w in text]
    return min(hits)[1] if hits else None


def seat_conflict(owner, branch, recipient=False):
    """Refuse an owner whose seat differs from the seat of the branch it writes under."""
    seat, named = branch_seat(branch), owner_seat(owner)
    if seat and named and seat != named:
        fix = (f"create the handoff branch with the recipient seat's prefix ({named}/handoff/... "
               f"or handoff/{named}/...) or correct --owner" if recipient
               else "use your own seat's branch prefix")
        raise CoordinationError(f"Branch {branch} belongs to the {seat} seat, but owner {owner!r} "
                                f"names the {named} seat first; {fix}")


def git_bytes(cwd, *args):
    # An inherited hook/parent Git environment must not redirect --root to a
    # different repository, index, object store or injected configuration.
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env["GIT_OPTIONAL_LOCKS"] = "0"
    # Replacement refs must not reinterpret a pinned commit/tree/blob ID.
    p = subprocess.run(["git", "--no-replace-objects", "-C", str(cwd), *args],
                       capture_output=True, env=env)
    if p.returncode:
        raise CoordinationError(p.stderr.decode(errors="replace").strip() or "Git command failed")
    return p.stdout


def git(cwd, *args):
    return git_bytes(cwd, *args).decode().strip()


def branch_identity(root, allow_detached=False):
    try:
        return git(root, "symbolic-ref", "--quiet", "--short", "HEAD")
    except CoordinationError:
        if allow_detached:
            return "detached@" + git(root, "rev-parse", "--verify", "HEAD^{commit}")
        raise CoordinationError("Owner operations require the claim's named branch; HEAD is detached")


def identity(cwd):
    root = Path(git(cwd, "rev-parse", "--show-toplevel")).resolve()
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir")).resolve()
    return root, common


def is_primary_checkout(root, common):
    git_entry = root / ".git"
    return git_entry.is_dir() and not git_entry.is_symlink() and common == git_entry.resolve()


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


def parse_iso_timestamp(raw):
    if not isinstance(raw, str) or not raw.strip():
        raise CoordinationError("Invalid timestamp in coordination record; preserve it and investigate")
    txt = raw.strip()
    if txt.endswith("Z"):
        txt = txt[:-1] + "+00:00"
    try:
        dt = datetime.fromisoformat(txt)
    except ValueError as exc:
        raise CoordinationError(f"Invalid ISO timestamp {raw!r}; preserve it and investigate") from exc
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.timestamp()


def canonical_paths(root, paths):
    for path in paths:
        resolved = (root / path).resolve()
        if not resolved.is_relative_to(root) or resolved != root / path:
            raise CoordinationError("Scope contains a symlink alias or leaves the worktree")


def evidence_path(raw):
    """Use explicit file paths without interpreting glob or Git pathspec syntax."""
    try:
        value = scope(raw)
    except CoordinationError as exc:
        raise CoordinationError("Evidence must be a literal repository-relative file path "
                                "without traversal, glob, backslash or .git components") from exc
    if "\0" in value:
        raise CoordinationError("Evidence path must not contain NUL characters")
    return value


def evidence_file(root, raw):
    relative = evidence_path(raw)
    path = root / relative
    current = root
    for part in PurePosixPath(relative).parts:
        current /= part
        if current.is_symlink():
            raise CoordinationError(f"Evidence contains a symlink alias: {relative}")
    try:
        regular = stat.S_ISREG(path.lstat().st_mode)
    except FileNotFoundError:
        regular = False
    if not regular:
        raise CoordinationError(f"Evidence must be an existing regular file in this worktree: {relative}")
    return relative, path


def evidence_blob(root, head, raw):
    """Read a literal regular-file receipt from the pinned tree, without a checkout."""
    relative = evidence_path(raw)
    entries = git_bytes(root, "--literal-pathspecs", "ls-tree", "-z", "--full-tree",
                        head, "--", relative).split(b"\0")
    entries = [entry for entry in entries if entry]
    if len(entries) != 1:
        raise CoordinationError(f"Evidence must be committed at submitted HEAD: {relative}")
    metadata, name = entries[0].split(b"\t", 1)
    mode, kind, blob = metadata.decode().split()
    if name != os.fsencode(relative) or mode not in ("100644", "100755") or kind != "blob":
        raise CoordinationError(f"Evidence must be a regular file blob at submitted HEAD: {relative}")
    return relative, blob, git_bytes(root, "cat-file", "blob", blob)


def committed_evidence(root, head, raw):
    relative, path = evidence_file(root, raw)
    _, blob, committed = evidence_blob(root, head, relative)
    if path.read_bytes() != committed:
        raise CoordinationError(f"Evidence bytes differ from submitted HEAD: {relative}")
    if dirty_scope(root, [relative]):
        raise CoordinationError(f"Evidence has staged or uncommitted changes: {relative}")
    return dict(path=relative, sha256=hashlib.sha256(committed).hexdigest(), head=head, blob=blob)


def verify_submission_evidence(root, head, receipts):
    """Verify even legacy receipts against submitted objects, never local files."""
    for receipt in receipts:
        relative, blob, committed = evidence_blob(root, head, receipt["path"])
        if (relative != receipt["path"] or
                hashlib.sha256(committed).hexdigest() != receipt["sha256"] or
                ("blob" in receipt and receipt["blob"] != blob) or
                ("head" in receipt and receipt["head"] != head)):
            raise CoordinationError(f"Evidence receipt differs from submitted HEAD: {relative}")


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
    if "role" in event and event["role"] != "integrator":
        raise CoordinationError("Invalid disposition role; preserve it and investigate")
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
                    evidence_path(receipt.get("path")) != receipt["path"] or
                    not isinstance(receipt.get("sha256"), str) or
                    not re.fullmatch(r"[0-9a-f]{64}", receipt["sha256"])):
                raise CoordinationError("Invalid recovery evidence; preserve it and investigate")


def validate_archived_row(row):
    if (not isinstance(row, dict) or "token" in row or
            not isinstance(row.get("task"), str) or not row["task"].strip() or
            row.get("state") != "released" or
            not isinstance(row.get("scopes"), list) or not row["scopes"] or
            type(row.get("expires_at")) not in (int, float) or
            not math.isfinite(row["expires_at"]) or
            not all(isinstance(row.get(k), str) and row[k] for k in
                    ("owner", "worktree", "base", "branch", "created_at", "heartbeat_at")) or
            not isinstance(row.get("history"), list) or
            not isinstance(row.get("evidence"), list) or
            not isinstance(row.get("dependencies"), list) or
            (row.get("session_id") is not None and not isinstance(row["session_id"], str))):
        raise CoordinationError("Invalid archived task record; preserve it and investigate")
    if (not Path(row["worktree"]).is_absolute() or
            not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", row["base"])):
        raise CoordinationError("Invalid archived task worktree/base; preserve it and investigate")
    for item in row["scopes"]:
        if scope(item) != item:
            raise CoordinationError("Noncanonical scope in archived registry")
    for event in row["history"]:
        if (not isinstance(event, dict) or
                event.get("action") not in ("renew", "release", "handoff", "submit") or
                not all(isinstance(event.get(k), str) and event[k]
                        for k in ("at", "owner", "worktree"))):
            raise CoordinationError("Invalid archived task history; preserve it and investigate")
        if "disposition" in event:
            validate_disposition(event)
    if "disposition" in row:
        if (row["disposition"] not in ("integrated", "recovered") or
                not row["history"] or
                row["history"][-1].get("disposition") != row["disposition"] or
                not isinstance(row.get("released_at"), str) or not row["released_at"]):
            raise CoordinationError("Invalid archived terminal disposition; preserve it and investigate")
    elif any("disposition" in event for event in row["history"]):
        raise CoordinationError("Missing archived terminal disposition; preserve it and investigate")


def validate(db, archived_tasks=()):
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
            if not isinstance(dep, str) or (dep not in db["tasks"] and dep not in archived_tasks) or dep == key:
                raise CoordinationError("Invalid task dependency; preserve it and investigate")
        for event in row["history"]:
            if (not isinstance(event, dict) or
                    event.get("action") not in ("renew", "release", "handoff", "submit") or
                    not all(isinstance(event.get(k), str) and event[k]
                            for k in ("at", "owner", "worktree"))):
                raise CoordinationError("Invalid task history; preserve it and investigate")
            if "disposition" in event:
                validate_disposition(event)
            if "operation" in event and (event["operation"] != "reissue" or
                    event["action"] != "renew" or
                    not isinstance(event.get("branch"), str) or not event["branch"]):
                raise CoordinationError("Invalid token reissue audit; preserve it and investigate")
            if event.get("operation") == "reissue" and ("actor" in event or "cwd" in event):
                if (not isinstance(event.get("actor"), str) or not event["actor"].strip() or
                        not isinstance(event.get("cwd"), str) or
                        not Path(event["cwd"]).is_absolute()):
                    raise CoordinationError("Invalid token reissue caller; preserve it and investigate")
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
            if "head" in evidence or "blob" in evidence:
                if (not object_id(evidence.get("head")) or not object_id(evidence.get("blob")) or
                        evidence["head"] != row.get("head") or
                        evidence_path(evidence["path"]) != evidence["path"]):
                    raise CoordinationError("Invalid committed submission evidence; preserve it and investigate")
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
    def __init__(self, cwd, lock_timeout=10.0):
        if (type(lock_timeout) not in (int, float) or
                not math.isfinite(lock_timeout) or lock_timeout <= 0):
            raise CoordinationError("Lock timeout must be finite and positive")
        self.lock_timeout = float(lock_timeout)
        self.root, self.common = identity(cwd)
        self.directory = self.common / "physproof-coordination"
        self.archive_path = self.directory / "archive.jsonl"
        self._archived_in_txn: dict[str, dict] = {}

    def _read_archive_unlocked(self) -> dict[str, dict]:
        if not self.archive_path.exists():
            return {}
        try:
            raw_lines = self.archive_path.read_text(encoding="utf-8").splitlines()
        except OSError as exc:
            raise CoordinationError(f"Cannot read coordination archive: {exc}") from exc
        archived: dict[str, dict] = {}
        for line_no, line in enumerate(raw_lines, start=1):
            txt = line.strip()
            if not txt:
                continue
            try:
                row = json.loads(txt, object_pairs_hook=unique_object)
            except ValueError as exc:
                raise CoordinationError(f"Cannot parse archive.jsonl line {line_no}: {exc}") from exc
            validate_archived_row(row)
            tid = row["task"]
            if tid not in archived:
                archived[tid] = row
        return archived

    @contextmanager
    def transaction(self, write=True):
        self.directory.mkdir(mode=0o700, exist_ok=True)
        lock_path = self.directory / "registry.lock"
        with lock_path.open("a+") as lock:
            deadline = time.monotonic() + self.lock_timeout
            while True:
                try:
                    fcntl.flock(lock, (fcntl.LOCK_EX if write else fcntl.LOCK_SH) | fcntl.LOCK_NB)
                    break
                except BlockingIOError as exc:
                    remaining = deadline - time.monotonic()
                    if remaining <= 0:
                        raise CoordinationError(f"Timed out after {self.lock_timeout:g}s waiting for "
                                                f"coordination lock: {lock_path}") from exc
                    time.sleep(min(0.05, remaining))
            path = self.directory / "registry.json"
            try:
                db = (json.loads(path.read_text(), object_pairs_hook=unique_object)
                      if path.exists() else {"schema_version": 1, "tasks": {}})
            except (ValueError, OSError) as exc:
                raise CoordinationError(f"Cannot read registry: {exc}") from exc
            self._archived_in_txn = self._read_archive_unlocked()
            try:
                validate(db, archived_tasks=self._archived_in_txn)
                yield db
                if write:
                    validate(db, archived_tasks=self._archived_in_txn)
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
            finally:
                self._archived_in_txn = {}

    def owner_location(self, db, task):
        row = db["tasks"].get(task)
        if not row:
            arch = self._archived_in_txn.get(task)
            if arch:
                detail = f" ({arch['disposition']})" if "disposition" in arch else ""
                raise CoordinationError(f"Task has been released{detail}")
            raise CoordinationError("Unknown task")
        if row["state"] == "released":
            detail = f" ({row['disposition']})" if "disposition" in row else ""
            raise CoordinationError(f"Task has been released{detail}")
        if Path(row["worktree"]).resolve() != self.root:
            raise CoordinationError("Run the owner operation from its recorded worktree")
        if branch_identity(self.root) != row["branch"]:
            raise CoordinationError(f"Claim belongs to branch {row['branch']}; restore that branch "
                                    "before an owner operation")
        canonical_paths(self.root, row["scopes"])
        return row

    def owned(self, db, task, token, fresh=False):
        row = db["tasks"].get(task)
        if not row:
            arch = self._archived_in_txn.get(task)
            if arch:
                detail = f" ({arch['disposition']})" if "disposition" in arch else ""
                raise CoordinationError(f"Task has been released{detail}")
            raise CoordinationError("Unknown task")
        if row["state"] == "released":
            detail = f" ({row['disposition']})" if "disposition" in row else ""
            raise CoordinationError(f"Task has been released{detail}")
        if row["token"] != token:
            raise CoordinationError(f"Stale ownership token; current owner is {row['owner']} "
                                    f"on {row['branch']} in {row['worktree']}")
        self.owner_location(db, task)
        if fresh and row["expires_at"] <= time.time():
            raise CoordinationError("Claim is stale; its owner must renew before work or submission")
        return row

    def reissue(self, task):
        """Rotate a lost token at its owner location, without renewing its lease."""
        with self.transaction() as db:
            row = self.owner_location(db, task)
            actor = os.environ.get("PHYSPROOF_AGENT", "").strip()
            if not actor:
                raise CoordinationError("Token reissue requires explicit PHYSPROOF_AGENT")
            caller_cwd = Path.cwd().resolve()
            if not caller_cwd.is_relative_to(self.root):
                raise CoordinationError("Run token reissue with the caller cwd inside its recorded worktree; "
                                        "--root does not authorize another caller location")
            # Schema-1 readers know renew; the extension distinguishes token
            # rotation from heartbeat/expiry renewal and contains no token.
            row["history"].append(dict(at=timestamp(), action="renew", operation="reissue",
                                       owner=row["owner"], worktree=row["worktree"], branch=row["branch"],
                                       actor=actor, cwd=str(caller_cwd)))
            row["token"] = str(uuid.uuid4())
            return dict(row)

    def claim(self, task, owner, scopes, base="HEAD", session=None, dependencies=(), ttl=1800,
              disallow_main=False):
        if not task.strip() or not owner.strip() or ttl < 1:
            raise CoordinationError("Task, owner and positive ttl are required")
        paths = sorted(set(scope(s) for s in scopes))
        # A comma-joined list is one literal path that fences none of its
        # files. Refused here, not in validate(), so older rows still load.
        if any("," in p for p in paths):
            raise CoordinationError("Scope contains a comma; pass one --scope per path")
        if any(overlaps(p, reserved) for p in paths for reserved in INTEGRATOR_PATHS):
            raise CoordinationError("Integrator-owned path: request this edit in the handoff")
        # Resolve symlink aliases before admitting ownership; out-of-tree paths
        # cannot be protected by this repository's registry.
        canonical_paths(self.root, paths)
        revision = git(self.root, "rev-parse", "--verify", f"{base}^{{commit}}")
        if revision != git(self.root, "rev-parse", "HEAD"):
            raise CoordinationError("Claim base must identify the current checkout HEAD")
        branch = branch_identity(self.root)
        if disallow_main and branch == "main" and is_primary_checkout(self.root, self.common):
            raise CoordinationError(
                "Refusing worker claim on branch 'main' in the primary checkout; "
                "create an isolated worktree on a claude/*, codex/*, or gemini/* branch first"
            )
        seat_conflict(owner, branch)
        with self.transaction() as db:
            if task in db["tasks"]:
                raise CoordinationError("Task id already exists; renew it or use a new id")
            if task in self._archived_in_txn:
                raise CoordinationError("Task ID already exists in archived registry; task IDs are never reused")
            for dep in dependencies:
                if dep not in db["tasks"] and dep not in self._archived_in_txn:
                    raise CoordinationError(f"Unknown dependency: {dep}")
            for row in db["tasks"].values():
                if row["state"] != "released" and any(overlaps(a, b) for a in paths for b in row["scopes"]):
                    raise CoordinationError(f"Scope reserved by {row['task']} ({row['owner']}); stale claims also block")
            row = dict(task=task, owner=owner, worktree=str(self.root), base=revision,
                       branch=branch,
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
                if not dest_branch.startswith(HANDOFF_PREFIXES):
                    raise CoordinationError("Use a named handoff/<seat>/<task> branch (vendor prefix optional)")
                seat_conflict(owner, dest_branch, recipient=True)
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
                head = git(self.root, "rev-parse", "--verify", "HEAD^{commit}")
                tree = git(self.root, "rev-parse", "--verify", f"{head}^{{tree}}")
                receipts = [committed_evidence(self.root, head, raw) for raw in evidence]
                if git(self.root, "rev-parse", "--verify", "HEAD^{commit}") != head:
                    raise CoordinationError("HEAD changed while checking submission evidence; retry")
                self.owner_location(db, task)
                row.update(state="submitted", head=head, tree=tree, evidence=receipts)
                event["head"] = row["head"]
            row["history"].append(event)
            return dict(row)

    def status(self, *, include_archived=False):
        with self.transaction(write=False) as db:
            rows = []
            if include_archived:
                for tid, arch_row in self._archived_in_txn.items():
                    if tid in db["tasks"]:
                        continue
                    row = {k: v for k, v in arch_row.items() if k != "token"}
                    row["stale"] = False
                    rows.append(row)
            for value in db["tasks"].values():
                row = {k: v for k, v in value.items() if k != "token"}
                row["stale"] = row["state"] != "released" and row["expires_at"] <= time.time()
                rows.append(row)
            return {"schema_version": 1, "shared_directory": str(self.directory), "tasks": rows}

    def archive(self, older_than_days=7.0, dry_run=False, allow_live_dependencies=False):
        """Move released tasks older than `older_than_days` out of registry.json into
        append-only archive.jsonl under registry.lock (secret-free, deduplicated,
        fsynced BEFORE registry.json rewrite)."""
        if (type(older_than_days) not in (int, float) or
                not math.isfinite(older_than_days) or older_than_days < 0):
            raise CoordinationError("older-than-days must be a finite non-negative number")
        cutoff_seconds = float(older_than_days) * 86400.0
        with self.transaction(write=not dry_run) as db:
            now = time.time()
            candidates: list[tuple[str, dict]] = []
            for tid, row in db["tasks"].items():
                if row["state"] != "released":
                    continue
                ref_ts = row.get("released_at") or row.get("heartbeat_at") or row["created_at"]
                if (now - parse_iso_timestamp(ref_ts)) >= cutoff_seconds:
                    clean = {k: v for k, v in row.items() if k != "token"}
                    validate_archived_row(clean)
                    candidates.append((tid, clean))

            # A remaining row may list an archive candidate as a dependency. The
            # archive-aware validate() accepts that, but every checkout that still
            # carries the older coordination.py validates dependencies against
            # registry.json alone and then rejects the WHOLE registry, for every
            # command. Refuse unless the caller says every such checkout is updated.
            candidate_ids = {tid for tid, _ in candidates}
            live_dependency_tasks = sorted({
                dep
                for tid, row in db["tasks"].items() if tid not in candidate_ids
                for dep in row["dependencies"] if dep in candidate_ids
            })
            if live_dependency_tasks and not dry_run and not allow_live_dependencies:
                raise CoordinationError(
                    f"archive would move {len(live_dependency_tasks)} released task(s) that "
                    "remaining rows still list as dependencies; a checkout with the older "
                    "coordination.py then rejects the whole registry. Run --dry-run to list "
                    "them, and pass --allow-live-dependencies only once every checkout with a "
                    "live claim carries the archive-aware script"
                )

            new_records = [clean for tid, clean in candidates if tid not in self._archived_in_txn]
            dedup_count = len(candidates) - len(new_records)

            if not dry_run and candidates:
                if new_records:
                    payload = "".join(
                        json.dumps(rec, sort_keys=True) + "\n" for rec in new_records
                    ).encode("utf-8")
                    fd = os.open(
                        self.archive_path,
                        os.O_WRONLY | os.O_CREAT | os.O_APPEND,
                        0o600,
                    )
                    try:
                        with os.fdopen(fd, "wb") as af:
                            af.write(payload)
                            af.flush()
                            os.fsync(af.fileno())
                    except BaseException:
                        raise
                    dir_fd = os.open(self.directory, os.O_RDONLY)
                    try:
                        os.fsync(dir_fd)
                    finally:
                        os.close(dir_fd)
                    for rec in new_records:
                        self._archived_in_txn[rec["task"]] = rec
                for tid, _ in candidates:
                    db["tasks"].pop(tid, None)
                remaining = len(db["tasks"])
                total_archived = len(self._archived_in_txn)
            else:
                remaining = len(db["tasks"]) - len(candidates)
                total_archived = len(self._archived_in_txn) + len(new_records)

            return {
                "mode": "dry-run" if dry_run else "apply",
                "older_than_days": float(older_than_days),
                "archive_path": str(self.archive_path),
                "archived_count": len(candidates),
                "archived_tasks": [tid for tid, _ in candidates],
                "live_dependency_tasks": live_dependency_tasks,
                "deduplicated_existing": dedup_count,
                "remaining_tasks": remaining,
                "total_archived_tasks": total_archived,
            }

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
                arch = self._archived_in_txn.get(task)
                if arch:
                    detail = f" ({arch['disposition']})" if "disposition" in arch else ""
                    raise CoordinationError(f"Task has already been released{detail}")
                raise CoordinationError("Unknown task")
            if row["state"] == "released":
                detail = f" ({row['disposition']})" if "disposition" in row else ""
                raise CoordinationError(f"Task has already been released{detail}")
            kind = "integrated" if command == "integrate" else "recovered"
            # Keep action=release so older worktrees can still validate/read the
            # common registry. Additional fields retain the specific operation.
            event = dict(at=timestamp(), action="release", disposition=kind,
                         owner=row["owner"], worktree=row["worktree"],
                         previous_state=row["state"], actor=actor,
                         role="integrator",
                         actor_worktree=str(self.root),
                         actor_branch=branch_identity(self.root, allow_detached=True),
                         authorization=authorization.strip())
            if command == "integrate":
                if row["state"] != "submitted":
                    raise CoordinationError("Integration requires a submitted claim")
                head = git(self.root, "rev-parse", "--verify", f"{row['head']}^{{commit}}")
                tree = git(self.root, "rev-parse", "--verify", f"{head}^{{tree}}")
                if head != row["head"] or tree != row["tree"]:
                    raise CoordinationError("Submitted head/tree does not match its Git objects")
                verify_submission_evidence(self.root, head, row["evidence"])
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
                    relative, path = evidence_file(self.root, raw)
                    receipts.append(dict(path=relative, sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
                event.update(reason=reason.strip(), evidence=receipts)
            # No owner path/branch access: that is exactly what may have been
            # lost. No files, worktrees or refs are removed or rewritten.
            row.update(state="released", disposition=kind, released_at=event["at"],
                       token=str(uuid.uuid4()))
            row["history"].append(event)
            return {k: v for k, v in row.items() if k != "token"}


def format_cli_status(full_status, *, active_only=False, task_ids=(), compact=False, full=False):
    all_rows = full_status["tasks"]
    if task_ids:
        wanted = set(task_ids)
        rows = [r for r in all_rows if r["task"] in wanted]
    else:
        rows = list(all_rows)
    summary = {
        "total": len(rows),
        "active": sum(1 for r in rows if r["state"] == "active"),
        "submitted": sum(1 for r in rows if r["state"] == "submitted"),
        "released": sum(1 for r in rows if r["state"] == "released"),
        "integrated": sum(1 for r in rows if r.get("disposition") == "integrated"),
        "recovered": sum(1 for r in rows if r.get("disposition") == "recovered"),
        "stale": sum(1 for r in rows if r.get("stale")),
    }
    if active_only or compact:
        rows = [r for r in rows if r["state"] != "released"]
    if compact:
        slim = [{k: v for k, v in r.items() if k != "history"} for r in rows]
        return {
            "schema_version": full_status["schema_version"],
            "shared_directory": full_status["shared_directory"],
            "summary": summary,
            "tasks": slim,
        }
    if not full and not task_ids:
        rows = [
            {k: v for k, v in r.items() if k != "history"} if r["state"] == "released" else r
            for r in rows
        ]
    return {
        "schema_version": full_status["schema_version"],
        "shared_directory": full_status["shared_directory"],
        "tasks": rows,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".")
    parser.add_argument("--lock-timeout", type=float, default=10.0,
                        help="Maximum registry lock wait in seconds (finite and positive; default 10)")
    sub = parser.add_subparsers(dest="command", required=True)
    p_status = sub.add_parser("status")
    p_status.add_argument("--active", action="store_true",
                          help="Include only non-closed (active/submitted) tasks")
    p_status.add_argument("--task", action="append", default=[],
                          help="Filter to specific task ID(s)")
    p_status.add_argument("--compact", action="store_true",
                          help="Emit summary counts + non-closed tasks without history")
    p_status.add_argument("--full", action="store_true",
                          help="Include multi-event history arrays and archived closed tasks")
    p_status.add_argument("--include-archived", action="store_true",
                          help="Include archived closed tasks from archive.jsonl")
    p_archive = sub.add_parser("archive")
    p_archive.add_argument("--older-than-days", type=float, default=7.0,
                           help="Archive released tasks older than N days (default: 7.0)")
    p_archive.add_argument("--dry-run", action="store_true",
                           help="Report eligible released tasks without mutating archive.jsonl or registry.json")
    p_archive.add_argument("--allow-live-dependencies", action="store_true",
                           help="Archive even when remaining rows depend on an archived task. "
                                "Older coordination.py checkouts then reject the registry; use "
                                "only once every checkout with a live claim is archive-aware")
    p = sub.add_parser("claim")
    p.add_argument("--task", required=True)
    p.add_argument("--owner", required=True)
    p.add_argument("--scope", action="append", required=True)
    p.add_argument("--base", default="HEAD")
    p.add_argument("--session")
    p.add_argument("--dependency", action="append", default=[])
    p.add_argument("--ttl", type=int, default=1800)
    p.add_argument("--disallow-main", action="store_true",
                   help="Refuse claiming on branch 'main' in the primary checkout")
    p.add_argument("--enforce-worktree", action="store_true",
                   help="Alias for --disallow-main")
    p.add_argument("--allow-main", action="store_true",
                   help="Allow claiming on primary checkout 'main' when explicitly authorized")
    p = sub.add_parser("reissue")
    p.add_argument("--task", required=True)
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
    for command_parser in sub.choices.values():
        command_parser.add_argument("--lock-timeout", type=float, default=argparse.SUPPRESS,
                                    help="Maximum registry lock wait in seconds")
    args = parser.parse_args()
    try:
        registry = Registry(args.root, lock_timeout=args.lock_timeout)
        if args.command == "status":
            include_archived = bool(args.include_archived or args.full or args.task)
            result = format_cli_status(
                registry.status(include_archived=include_archived),
                active_only=args.active,
                task_ids=args.task,
                compact=args.compact,
                full=args.full,
            )
        elif args.command == "archive":
            result = registry.archive(
                older_than_days=args.older_than_days,
                dry_run=args.dry_run,
                allow_live_dependencies=args.allow_live_dependencies,
            )
        elif args.command == "claim":
            disallow_main = bool(
                args.disallow_main
                or args.enforce_worktree
                or (
                    owner_seat(args.owner) is not None
                    and not args.allow_main
                    and os.environ.get("PHYSPROOF_ALLOW_MAIN_CLAIM") != "1"
                )
            )
            result = registry.claim(args.task, args.owner, args.scope, args.base, args.session,
                                    args.dependency, args.ttl, disallow_main=disallow_main)
        elif args.command == "reissue":
            result = registry.reissue(args.task)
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

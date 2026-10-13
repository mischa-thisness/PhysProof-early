#!/usr/bin/env python3
"""proposal-queue.py — manage `.proposals.json` (the governance proposal queue).

The queue is Claude's mechanism for level-2 and level-3 initiatives per
AUTONOMY.md. Each proposal has an id, level, title, rationale, session of
origin, status, expiry, and resolution note.

Usage:
    python3 scripts/proposal-queue.py new --title "..." --level 2 --rationale "..." [--session N]
    python3 scripts/proposal-queue.py list [--status open|approved|rejected|expired|all]
    python3 scripts/proposal-queue.py show <id>
    python3 scripts/proposal-queue.py approve <id> [--note "..."]
    python3 scripts/proposal-queue.py reject  <id> [--note "..."]
    python3 scripts/proposal-queue.py withdraw <id> [--note "..."]
    python3 scripts/proposal-queue.py expire           # process auto-expiries (runs in learning loop)
    python3 scripts/proposal-queue.py stats            # counts by status/level

Conventions:
- Proposal IDs: `prop-YYYY-MM-DD-NNN` where NNN is the daily sequence.
- Dates are ISO 8601 UTC.
- `status` ∈ {open, approved, rejected, expired, withdrawn}.
- Auto-expiry: 30 days after creation. Silence = rejection per AUTONOMY.md.
- The queue is append-only for audit: resolved proposals stay in the file.
"""
from __future__ import annotations

import argparse
import json
import fcntl
import time
from contextlib import contextmanager
import sys
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
QUEUE_PATH = ROOT / ".proposals.json"
EXPIRY_DAYS = 30
VALID_STATUSES = {"open", "approved", "rejected", "expired", "withdrawn"}

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _atomic_json import write_json  # noqa: E402


def _load() -> dict[str, Any]:
    if not QUEUE_PATH.exists():
        return {"version": 1, "proposals": []}
    with QUEUE_PATH.open() as f:
        data = json.load(f)
    if not isinstance(data, dict) or data.get("version") != 1 or not isinstance(data.get("proposals"), list):
        raise ValueError("proposal queue must be a version-1 object with a proposals array")
    ids = set()
    for entry in data["proposals"]:
        if not isinstance(entry, dict):
            raise ValueError("proposal entries must be objects")
        for key in ("id", "title", "rationale", "created_at", "expires_at"):
            if not isinstance(entry.get(key), str) or not entry[key].strip():
                raise ValueError(f"proposal entry has no valid {key}")
        if entry["id"] in ids:
            raise ValueError(f"duplicate proposal id: {entry['id']}")
        ids.add(entry["id"])
        if entry.get("status") not in VALID_STATUSES or entry.get("level") not in (1, 2, 3):
            raise ValueError(f"proposal {entry['id']} has invalid status or level")
        _parse_iso(entry["created_at"])
        _parse_iso(entry["expires_at"])
    return data


@contextmanager
def queue_lock():
    """Serialize the full read/modify/write transaction, not only the rename.

    The separate lock inode survives atomic replacement of QUEUE_PATH. This
    coordinates cooperating commands in one checkout; task claims still govern
    ownership and merges across worktrees.
    """
    with QUEUE_PATH.with_name(QUEUE_PATH.name + ".lock").open("a") as lock:
        deadline = time.monotonic() + 10
        while True:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                if time.monotonic() >= deadline:
                    raise TimeoutError("proposal queue lock timed out after 10 seconds")
                time.sleep(0.05)
        try:
            yield
        finally:
            fcntl.flock(lock, fcntl.LOCK_UN)



def _save(data: dict[str, Any]) -> None:
    # tmp + os.replace: the queue is the governance audit trail — a crash or
    # concurrent reader mid-write must never observe a truncated file.
    write_json(QUEUE_PATH, data, indent=2, sort_keys=False, trailing_newline=True)


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _iso(dt: datetime) -> str:
    return dt.strftime("%Y-%m-%dT%H:%M:%SZ")


def _parse_iso(s: str) -> datetime:
    return datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def _next_id(data: dict[str, Any], now: datetime) -> str:
    prefix = f"prop-{now.strftime('%Y-%m-%d')}"
    same_day = [p["id"] for p in data["proposals"] if p["id"].startswith(prefix)]
    sequences = [int(pid.rsplit("-", 1)[1]) for pid in same_day
                 if pid.rsplit("-", 1)[1].isdigit()]
    seq = max(sequences, default=0) + 1
    return f"{prefix}-{seq:03d}"


def _find(data: dict[str, Any], proposal_id: str) -> dict[str, Any]:
    for p in data["proposals"]:
        if p["id"] == proposal_id:
            return p
    print(f"error: no proposal with id {proposal_id!r}", file=sys.stderr)
    sys.exit(1)


def cmd_new(args: argparse.Namespace) -> None:
    if not args.title.strip() or not args.rationale.strip():
        print("error: --title and --rationale are required", file=sys.stderr)
        sys.exit(1)
    if args.level not in {1, 2, 3}:
        print(f"error: --level must be 1, 2, or 3 (got {args.level})", file=sys.stderr)
        print("note: level 0 is silent auto-execute and does not need a proposal.", file=sys.stderr)
        print("note: level 4 is user-only and Claude refuses autonomously.", file=sys.stderr)
        sys.exit(1)

    data = _load()
    now = _now()
    pid = _next_id(data, now)
    expires = now + timedelta(days=EXPIRY_DAYS)

    entry = {
        "id": pid,
        "created_at": _iso(now),
        "expires_at": _iso(expires),
        "session": args.session,
        "level": args.level,
        "title": args.title.strip(),
        "rationale": args.rationale.strip(),
        "status": "open",
        "resolved_at": None,
        "resolution_note": None,
    }
    data["proposals"].append(entry)
    _save(data)
    print(f"created {pid} (level {args.level}, expires {_iso(expires)})")
    print(f"  title: {entry['title']}")


def cmd_list(args: argparse.Namespace) -> None:
    data = _load()
    proposals = data["proposals"]
    status_filter = args.status
    if status_filter and status_filter != "all":
        if status_filter not in VALID_STATUSES:
            print(f"error: invalid --status {status_filter!r}", file=sys.stderr)
            sys.exit(1)
        proposals = [p for p in proposals if p["status"] == status_filter]

    if not proposals:
        print("(no proposals)")
        return

    # Sort: open first (by creation date desc), then by resolved_at desc
    def sort_key(p):
        if p["status"] == "open":
            return (0, p["created_at"])
        return (1, p.get("resolved_at") or p["created_at"])

    proposals.sort(key=sort_key, reverse=False)

    for p in proposals:
        level_tag = {1: "L1", 2: "L2", 3: "L3"}.get(p["level"], f"L{p['level']}")
        status_tag = p["status"].upper()
        age = _age_str(p)
        print(f"  {p['id']}  [{level_tag}] [{status_tag:>9}] {age:>10}  {p['title']}")


def _age_str(p: dict[str, Any]) -> str:
    now = _now()
    created = _parse_iso(p["created_at"])
    delta = now - created
    days = delta.days
    if days == 0:
        hrs = delta.seconds // 3600
        return f"{hrs}h old"
    return f"{days}d old"


def cmd_show(args: argparse.Namespace) -> None:
    data = _load()
    p = _find(data, args.id)
    print(json.dumps(p, indent=2))


def _resolve(pid: str, new_status: str, note: str | None) -> None:
    if new_status not in {"approved", "rejected", "withdrawn"}:
        raise ValueError(f"invalid resolution status {new_status!r}")
    data = _load()
    p = _find(data, pid)
    if p["status"] != "open":
        print(f"error: proposal {pid} is already {p['status']}, cannot resolve", file=sys.stderr)
        sys.exit(1)
    now = _now()
    p["status"] = new_status
    p["resolved_at"] = _iso(now)
    p["resolution_note"] = (note or "").strip() or None
    _save(data)
    print(f"{new_status}: {pid}")
    print(f"  title: {p['title']}")
    if note:
        print(f"  note:  {note}")


def cmd_approve(args: argparse.Namespace) -> None:
    _resolve(args.id, "approved", args.note)


def cmd_reject(args: argparse.Namespace) -> None:
    _resolve(args.id, "rejected", args.note)


def cmd_withdraw(args: argparse.Namespace) -> None:
    _resolve(args.id, "withdrawn", args.note)


def cmd_expire(args: argparse.Namespace) -> None:
    """Process auto-expiries. Meant to be called from the learning loop."""
    data = _load()
    now = _now()
    expired_count = 0
    for p in data["proposals"]:
        if p["status"] != "open":
            continue
        if _parse_iso(p["expires_at"]) <= now:
            p["status"] = "expired"
            p["resolved_at"] = _iso(now)
            p["resolution_note"] = "auto-expired after 30 days of silence (= rejection per AUTONOMY.md)"
            expired_count += 1
    if expired_count:
        _save(data)
    print(f"expired {expired_count} proposal(s)")


def cmd_stats(args: argparse.Namespace) -> None:
    data = _load()
    total = len(data["proposals"])
    by_status: dict[str, int] = {}
    by_level: dict[int, int] = {}
    for p in data["proposals"]:
        by_status[p["status"]] = by_status.get(p["status"], 0) + 1
        by_level[p["level"]] = by_level.get(p["level"], 0) + 1
    print(f"proposals: {total} total")
    for st in ("open", "approved", "rejected", "expired", "withdrawn"):
        n = by_status.get(st, 0)
        if n:
            print(f"  {st:>10}: {n}")
    print("by level:")
    for lvl in sorted(by_level):
        print(f"  L{lvl}: {by_level[lvl]}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_new = sub.add_parser("new", help="create a new proposal")
    p_new.add_argument("--title", required=True)
    p_new.add_argument("--rationale", required=True)
    p_new.add_argument("--level", type=int, required=True, choices=[1, 2, 3])
    p_new.add_argument("--session", type=int, default=None)
    p_new.set_defaults(func=cmd_new)

    p_list = sub.add_parser("list", help="list proposals")
    p_list.add_argument("--status", default="open", help="open|approved|rejected|expired|withdrawn|all (default: open)")
    p_list.set_defaults(func=cmd_list)

    p_show = sub.add_parser("show", help="show a proposal in full")
    p_show.add_argument("id")
    p_show.set_defaults(func=cmd_show)

    p_approve = sub.add_parser("approve", help="approve a proposal")
    p_approve.add_argument("id")
    p_approve.add_argument("--note", default=None)
    p_approve.set_defaults(func=cmd_approve)

    p_reject = sub.add_parser("reject", help="reject a proposal")
    p_reject.add_argument("id")
    p_reject.add_argument("--note", default=None)
    p_reject.set_defaults(func=cmd_reject)

    p_withdraw = sub.add_parser("withdraw", help="withdraw a proposal (Claude changed mind)")
    p_withdraw.add_argument("id")
    p_withdraw.add_argument("--note", default=None)
    p_withdraw.set_defaults(func=cmd_withdraw)

    p_expire = sub.add_parser("expire", help="process auto-expiries (idempotent)")
    p_expire.set_defaults(func=cmd_expire)

    p_stats = sub.add_parser("stats", help="summary counts")
    p_stats.set_defaults(func=cmd_stats)

    args = parser.parse_args()
    try:
        if args.cmd in {"new", "approve", "reject", "withdraw", "expire"}:
            with queue_lock():
                args.func(args)
        else:
            args.func(args)
    except (ValueError, OSError, TimeoutError) as exc:
        parser.exit(1, f"error: {exc}\n")


if __name__ == "__main__":
    main()

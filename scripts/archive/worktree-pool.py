#!/usr/bin/env python3
"""worktree-pool.py — 4-hot-worktree pool registry (QW-8, s469, initial).

Hot worktrees are pre-warmed git worktrees that parallel-agent
dispatchers claim from a fixed pool, work in, then release back. This
script is the registry: it tracks pool state in
`.worktree-pool.json`, provides claim/release/status commands, and
nominates 4 default paths.

The actual worktree creation (`git worktree add ...`) is left to the
operator or to a future wrapper; this script's job is the *state-
keeping* surface that downstream tools (meta-orchestrator, parallel-
prove.sh) can consume without re-implementing pool management each
time.

Usage:
    python3 scripts/worktree-pool.py status
    python3 scripts/worktree-pool.py claim AGENT_ID
    python3 scripts/worktree-pool.py release AGENT_ID
    python3 scripts/worktree-pool.py reset

Concurrency: claim/release/reset are read-modify-write, and the whole point
of the pool is parallel dispatchers — so each mutation holds an exclusive
fcntl.flock on a sidecar lockfile (same idiom as lake-build.sh), and saves
go through tmp+os.replace. Without the lock, two concurrent claims both
read the same state and both receive hot-1 — the session-187 "two agents in
one worktree" build-stampede class.

Exit codes:
    0 — operation succeeded
    1 — pool exhausted (claim) or AGENT_ID not found (release)
    2 — bad invocation
    3 — registry unparseable (fail-loud; inspect, then `reset` deliberately)
"""
from __future__ import annotations

import argparse
import copy
import fcntl
import json
import sys
import time
from contextlib import contextmanager
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
POOL_FILE = PROJECT_DIR / ".worktree-pool.json"
LOCK_FILE = PROJECT_DIR / ".worktree-pool.json.lock"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _atomic_json import write_json  # noqa: E402

DEFAULT_POOL = [
    {"path": ".worktrees/hot-1", "state": "free", "claimant": None, "claimed_at": None},
    {"path": ".worktrees/hot-2", "state": "free", "claimant": None, "claimed_at": None},
    {"path": ".worktrees/hot-3", "state": "free", "claimant": None, "claimed_at": None},
    {"path": ".worktrees/hot-4", "state": "free", "claimant": None, "claimed_at": None},
]


@contextmanager
def pool_lock():
    """Exclusive flock guarding every pool read-modify-write."""
    with open(LOCK_FILE, "w") as fh:
        fcntl.flock(fh.fileno(), fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(fh.fileno(), fcntl.LOCK_UN)


def load_pool() -> list:
    if not POOL_FILE.exists():
        return copy.deepcopy(DEFAULT_POOL)
    try:
        data = json.loads(POOL_FILE.read_text())
    except Exception as exc:
        # Fail LOUD instead of silently resetting to all-free defaults —
        # a reset here would erase live claims and hand the same worktree
        # to a second agent.
        print(f"  !! {POOL_FILE.name} is unparseable ({exc}) — refusing to "
              f"reset live claims.", file=sys.stderr)
        print("     Inspect the file, then run `worktree-pool.py reset` to "
              "rebuild it deliberately.", file=sys.stderr)
        sys.exit(3)
    pool = data.get("pool")
    return pool if pool else copy.deepcopy(DEFAULT_POOL)


def save_pool(pool: list) -> None:
    write_json(POOL_FILE, {"pool": pool, "updated_at": int(time.time())}, indent=2)


def cmd_status(_args) -> int:
    pool = load_pool()
    print(f"  worktree pool ({len(pool)} slot(s)):")
    for slot in pool:
        gl = "✓" if slot["state"] == "free" else "·"
        c = f"claimed by {slot['claimant']}" if slot["claimant"] else "(free)"
        print(f"    {gl} {slot['path']:<24} {slot['state']:<8} {c}")
    return 0


def cmd_claim(args) -> int:
    with pool_lock():
        pool = load_pool()
        for slot in pool:
            if slot["state"] == "free":
                slot["state"] = "claimed"
                slot["claimant"] = args.agent_id
                slot["claimed_at"] = int(time.time())
                save_pool(pool)
                print(slot["path"])  # stdout = the claimed path (consumer-friendly)
                return 0
    print("  pool exhausted; no free slots", file=sys.stderr)
    return 1


def cmd_release(args) -> int:
    with pool_lock():
        pool = load_pool()
        found = False
        for slot in pool:
            if slot["claimant"] == args.agent_id:
                slot["state"] = "free"
                slot["claimant"] = None
                slot["claimed_at"] = None
                found = True
        save_pool(pool)
    if not found:
        print(f"  no slot claimed by {args.agent_id}", file=sys.stderr)
        return 1
    print(f"  released slot(s) held by {args.agent_id}")
    return 0


def cmd_reset(_args) -> int:
    with pool_lock():
        save_pool(copy.deepcopy(DEFAULT_POOL))
    print("  worktree pool reset to defaults (4 hot-N free slots)")
    return 0


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("status").set_defaults(func=cmd_status)
    p_c = sub.add_parser("claim"); p_c.add_argument("agent_id"); p_c.set_defaults(func=cmd_claim)
    p_r = sub.add_parser("release"); p_r.add_argument("agent_id"); p_r.set_defaults(func=cmd_release)
    sub.add_parser("reset").set_defaults(func=cmd_reset)
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

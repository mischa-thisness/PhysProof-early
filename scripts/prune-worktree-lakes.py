#!/usr/bin/env python3
"""prune-worktree-lakes.py — Reclaim redundant .lake/ directories in closed worktrees.

Dry-run by default (--dry-run). Deletion occurs ONLY when --apply is passed.
Never removes worktrees, branches, commits, or uncommitted files: only the
reproducible `<worktree>/.lake` cache directory inside linked worktrees that meet
ALL four safety invariants:
  1. Not the primary repository checkout;
  2. Coordination registry shows the worktree's task(s) are closed
     (state == "released", e.g. disposition == "integrated") with zero
     active/submitted claims;
  3. `git status --porcelain --untracked-files=normal` is completely empty;
  4. Worktree `HEAD` is an ancestor of `origin/main`.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys


SCRIPT_DIR = Path(__file__).resolve().parent


def load_coordination_module():
    spec = importlib.util.spec_from_file_location("coordination", SCRIPT_DIR / "coordination.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def run_git(cwd: Path, *args: str) -> subprocess.CompletedProcess[str]:
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env["GIT_OPTIONAL_LOCKS"] = "0"
    return subprocess.run(
        ["git", "--no-replace-objects", "-C", str(cwd), *args],
        env=env,
        capture_output=True,
        text=True,
    )


def list_worktrees(repo: Path) -> list[dict]:
    res = run_git(repo, "worktree", "list", "--porcelain")
    if res.returncode != 0:
        raise RuntimeError(res.stderr.strip() or "git worktree list failed")
    rows: list[dict] = []
    cur: dict = {}
    for line in res.stdout.splitlines():
        if line.startswith("worktree "):
            if cur:
                rows.append(cur)
            cur = {"path": line[9:], "locked": False, "prunable": False}
        elif line.startswith("branch "):
            cur["branch"] = line[7:].removeprefix("refs/heads/")
        elif line == "detached":
            cur["branch"] = "(detached)"
        elif line.startswith("locked"):
            cur["locked"] = True
        elif line.startswith("prunable"):
            cur["prunable"] = True
    if cur:
        rows.append(cur)
    return rows


def measure_tree(root: Path) -> tuple[int, int]:
    """Return (apparent_bytes, inode_count) under root without following symlinks."""
    total_bytes = 0
    total_inodes = 0
    seen_inodes: set[tuple[int, int]] = set()
    stack = [root]
    while stack:
        current = stack.pop()
        try:
            st = current.lstat()
        except OSError:
            continue
        total_inodes += 1
        key = (st.st_dev, st.st_ino)
        if key not in seen_inodes:
            seen_inodes.add(key)
            total_bytes += st.st_size
        if current.is_dir() and not current.is_symlink():
            try:
                with os.scandir(current) as it:
                    for entry in it:
                        try:
                            est = entry.stat(follow_symlinks=False)
                        except OSError:
                            continue
                        if entry.is_dir(follow_symlinks=False):
                            stack.append(Path(entry.path))
                        else:
                            total_inodes += 1
                            ekey = (est.st_dev, est.st_ino)
                            if ekey not in seen_inodes:
                                seen_inodes.add(ekey)
                                total_bytes += est.st_size
            except OSError:
                continue
    return total_bytes, total_inodes


def human_bytes(n: int) -> str:
    val = float(n)
    for unit in ("B", "KiB", "MiB", "GiB", "TiB"):
        if val < 1024.0 or unit == "TiB":
            return f"{val:.2f} {unit}" if unit != "B" else f"{int(val)} B"
        val /= 1024.0
    return f"{n} B"


def evaluate_worktree(
    wt: dict,
    primary_root: Path,
    tasks_by_worktree: dict[Path, list[dict]],
    origin_main_sha: str | None,
) -> tuple[bool, str, list[str]]:
    wt_path = Path(wt["path"])
    if not wt_path.is_dir():
        return False, "worktree_missing", []
    resolved = wt_path.resolve()
    if resolved == primary_root:
        return False, "primary_checkout", []
    if wt.get("locked"):
        return False, "worktree_locked", []
    lake_dir = wt_path / ".lake"
    if lake_dir.is_symlink():
        return False, "symlink_lake", []
    if not lake_dir.is_dir():
        return False, "no_lake_dir", []

    matching = tasks_by_worktree.get(resolved, [])
    task_names = [t["task"] for t in matching]
    if not matching:
        return False, "unregistered_in_coordination", []
    if any(t.get("state") not in ("released", "integrated") for t in matching):
        return False, "active_or_submitted_claim", task_names

    st = run_git(wt_path, "status", "--porcelain", "--untracked-files=normal")
    if st.returncode != 0 or st.stdout.strip():
        return False, "dirty_worktree", task_names

    if not origin_main_sha:
        return False, "missing_origin_main_ref", task_names
    head_res = run_git(wt_path, "rev-parse", "--verify", "HEAD^{commit}")
    if head_res.returncode != 0:
        return False, "invalid_head", task_names
    anc = run_git(wt_path, "merge-base", "--is-ancestor", head_res.stdout.strip(), origin_main_sha)
    if anc.returncode != 0:
        return False, "head_not_ancestor_of_origin_main", task_names

    return True, "eligible", task_names


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", default=".", help="Repository checkout path (default: .)")
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true", default=True,
                      help="Report reclaimable .lake/ directories without deleting (default)")
    mode.add_argument("--apply", action="store_true",
                      help="Delete eligible redundant .lake/ directories")
    ap.add_argument("--json", action="store_true", help="Emit structured JSON report")
    args = ap.parse_args(argv)

    coord = load_coordination_module()
    repo_root = Path(args.root).resolve()
    reg = coord.Registry(repo_root)
    primary_root = (reg.common.parent).resolve()
    status = reg.status(include_archived=True)

    tasks_by_worktree: dict[Path, list[dict]] = {}
    for row in status["tasks"]:
        try:
            wpath = Path(row["worktree"]).resolve()
        except OSError:
            continue
        tasks_by_worktree.setdefault(wpath, []).append(row)

    origin_ref = run_git(repo_root, "rev-parse", "--verify", "refs/remotes/origin/main^{commit}")
    if origin_ref.returncode != 0:
        origin_ref = run_git(repo_root, "rev-parse", "--verify", "origin/main^{commit}")
    origin_main_sha = origin_ref.stdout.strip() if origin_ref.returncode == 0 else None

    wts = list_worktrees(repo_root)
    candidates: list[dict] = []
    skipped: list[dict] = []
    reclaimed_count = 0
    total_bytes = 0
    total_inodes = 0

    for wt in wts:
        ok, reason, task_names = evaluate_worktree(wt, primary_root, tasks_by_worktree, origin_main_sha)
        wt_path = Path(wt["path"])
        if not ok:
            skipped.append({
                "worktree": str(wt_path),
                "branch": wt.get("branch", "?"),
                "reason": reason,
                "tasks": task_names,
            })
            continue
        lake_dir = wt_path / ".lake"
        b_count, i_count = measure_tree(lake_dir)
        reclaimed = False
        if args.apply:
            # Re-verify safety invariants immediately before removal
            ok_now, reason_now, _ = evaluate_worktree(wt, primary_root, tasks_by_worktree, origin_main_sha)
            if not ok_now:
                skipped.append({
                    "worktree": str(wt_path),
                    "branch": wt.get("branch", "?"),
                    "reason": reason_now,
                    "tasks": task_names,
                })
                continue
            shutil.rmtree(lake_dir)
            reclaimed = True
            reclaimed_count += 1
        total_bytes += b_count
        total_inodes += i_count
        candidates.append({
            "worktree": str(wt_path),
            "branch": wt.get("branch", "?"),
            "tasks": task_names,
            "lake_path": str(lake_dir),
            "bytes": b_count,
            "human_bytes": human_bytes(b_count),
            "inodes": i_count,
            "reclaimed": reclaimed,
        })

    report = {
        "mode": "apply" if args.apply else "dry-run",
        "primary_checkout": str(primary_root),
        "origin_main": origin_main_sha,
        "eligible_lake_directories": len(candidates),
        "reclaimed_lake_directories": reclaimed_count,
        "savings_bytes": total_bytes,
        "savings_human": human_bytes(total_bytes),
        "savings_inodes": total_inodes,
        "candidates": candidates,
        "skipped": skipped,
    }

    if args.json:
        print(json.dumps(report, indent=2))
        return 0

    action_word = "Reclaimed" if args.apply else "Would reclaim (dry-run)"
    print(f"prune-worktree-lakes.py [{report['mode']}]")
    print(f"  {action_word}: {len(candidates)} .lake/ director{'y' if len(candidates) == 1 else 'ies'}")
    print(f"  Disk savings:  {human_bytes(total_bytes)} ({total_bytes:,} bytes)")
    print(f"  Inode savings: {total_inodes:,} inodes")
    for item in candidates:
        tag = "RECLAIMED" if item["reclaimed"] else "ELIGIBLE"
        print(f"    [{tag}] {item['lake_path']} ({item['human_bytes']}, {item['inodes']:,} inodes; tasks={','.join(item['tasks'])})")
    if not args.apply and candidates:
        print("  Pass --apply to remove these redundant .lake/ directories.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""seats.py: who is working where in this repository, read-only.

Several authors work PhysProof at once: the autonomous loop and Claude
Remote Control threads in the main checkout or in .claude/worktrees/, the
Codex app in ~/.codex/worktrees/, and other machines through the remotes.
Nothing showed all of them in one place, so seats guessed: two threads
inferred the wrong owner for 97 uncommitted changes on 2026-10-11, and a
proof target was nearly re-done after Codex had already proved it.

For every checkout of this repository (git worktree list) this prints the
branch, its distance from origin/main, how many entries are uncommitted, the
last commit time, the session number and newest journal it sees, and the
lifecycle, build, deploy and agent processes running inside it. With --live
it also reads the live dashboard's revision. It changes nothing; --fetch
updates only the remote-tracking refs of origin/main and sourcehut/main.

Usage:
  python3 scripts/seats.py [--fetch] [--live] [--json] [--all]
  --all also lists checkouts with nothing uncommitted and nothing running
  that are more than 7 days behind (old merge and recovery trees).
"""
import argparse
import datetime as dt
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import urllib.request

PROCESS_PATTERN = re.compile(
    r"(session-loop\.sh|start-session\.sh|end-session\.sh|superend-session\.sh|"
    r"deploy-dashboard\.sh|push-dashboard\.sh|dashboard-autosync\.sh|lake-build\.sh|"
    r"\blake\b|\blean\b|emit-sysmetrics\.py|push-inverter\.sh|"
    r"\bcodex\b|\bclaude\b)")
JOURNAL_RE = re.compile(r"^session-(\d+)\.md$")


def git(*args, cwd=None, check=False):
    result = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True)
    if check and result.returncode != 0:
        raise RuntimeError(result.stderr.strip())
    return result.stdout.strip() if result.returncode == 0 else None


def worktrees(repo):
    rows, cur = [], {}
    for line in (git("worktree", "list", "--porcelain", cwd=repo) or "").splitlines():
        if line.startswith("worktree "):
            if cur:
                rows.append(cur)
            cur = {"path": line[9:]}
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


def newest_journal(path):
    best = None
    try:
        for name in os.listdir(Path(path) / "JOURNAL"):
            m = JOURNAL_RE.match(name)
            if m and (best is None or int(m.group(1)) > best):
                best = int(m.group(1))
    except OSError:
        return None, None
    if best is None:
        return None, None
    author = None
    try:
        with open(Path(path) / "JOURNAL" / f"session-{best:03d}.md") as f:
            for _, line in zip(range(40), f):
                m = re.search(r"\bAuthor:\s*\**\s*([^*\n]+)", line)
                if m:
                    author = re.split(r" · |\. |\(", m.group(1))[0].strip(" .")
                    break
    except OSError:
        pass
    return best, author


def processes(checkouts):
    """Map checkout path -> interesting processes whose cwd is inside it."""
    roots = sorted((str(Path(c).resolve()) for c in checkouts), key=len, reverse=True)
    found = {r: [] for r in roots}
    uid = os.getuid()
    for pid in filter(str.isdigit, os.listdir("/proc")):
        try:
            if os.stat(f"/proc/{pid}").st_uid != uid:
                continue
            cwd = os.readlink(f"/proc/{pid}/cwd")
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                cmd = f.read().replace(b"\0", b" ").decode(errors="replace").strip()
        except OSError:
            continue
        # Match the program and script names only, not arguments that merely
        # mention a path such as .claude/ (a grep or sed over the repo).
        head = " ".join(os.path.basename(t) for t in cmd.split()[:4])
        if not cmd or not PROCESS_PATTERN.search(head) or "seats.py" in head:
            continue
        if "/disclaimer " in cmd.split(" -- ")[0] + " ":
            continue  # the desktop app's wrapper around the claude process below
        for root in roots:
            if cwd == root or cwd.startswith(root + os.sep):
                found[root].append({"pid": int(pid), "cmd": label(cmd)})
                break
    return found


def label(cmd):
    """A short name for an agent process; other commands are shortened."""
    first = os.path.basename(cmd.split(" ", 1)[0])
    model = re.search(r"--model[= ](\S+)", cmd)
    if first == "claude":
        return "Claude Code session" + (f" ({model.group(1)})" if model else "")
    if first == "codex" or "/codex " in cmd[:200]:
        return "Codex"
    return cmd[:120]


def live_revision(url):
    try:
        req = urllib.request.Request(url.rstrip("/") + "/api/history",
                                     headers={"User-Agent": "physproof-seats/1"})
        with urllib.request.urlopen(req, timeout=10) as r:
            history = json.load(r)
        last = (history[-1] if isinstance(history, list) and history else {}) or {}
        return {"git_hash": last.get("git_hash"), "synced_at": last.get("timestamp")}
    except Exception as exc:  # report, never raise: this is a status view
        return {"error": str(exc)[:120]}


def describe(repo, wt, procs, now):
    path = wt["path"]
    row = {"path": path, "branch": wt.get("branch", "?"), "locked": wt.get("locked", False)}
    if not os.path.isdir(path):
        row["missing"] = True
        return row
    status = git("status", "--porcelain", "--untracked-files=normal", cwd=path)
    row["uncommitted"] = None if status is None else len([l for l in status.splitlines() if l])
    counts = git("rev-list", "--left-right", "--count", "origin/main...HEAD", cwd=path)
    if counts:
        behind, ahead = (int(x) for x in counts.split())
        row["behind"], row["ahead"] = behind, ahead
    ts = git("log", "-1", "--format=%ct", cwd=path)
    if ts:
        row["last_commit_hours"] = round((now - int(ts)) / 3600, 1)
    try:
        row["session_number"] = Path(path, ".session-number").read_text().strip() or None
    except OSError:
        row["session_number"] = None
    row["newest_journal"], row["journal_author"] = newest_journal(path)
    row["processes"] = procs.get(str(Path(path).resolve()), [])
    return row


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--fetch", action="store_true", help="fetch origin/main and sourcehut/main first")
    ap.add_argument("--live", action="store_true", help="read the live dashboard revision")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--all", action="store_true", help="include idle trees more than 7 days behind")
    args = ap.parse_args()

    repo = git("rev-parse", "--show-toplevel")
    if not repo:
        sys.exit("seats.py: not inside a git checkout")
    common = Path(git("rev-parse", "--path-format=absolute", "--git-common-dir", cwd=repo))
    primary = str(common.parent)
    if args.fetch:
        for remote in ("origin", "sourcehut"):
            if git("remote", "get-url", remote, cwd=repo):
                subprocess.run(["git", "fetch", "-q", "--no-tags", remote, "main"], cwd=repo,
                               env={**os.environ, "GIT_TERMINAL_PROMPT": "0"},
                               capture_output=True, timeout=60)
    now = int(dt.datetime.now().timestamp())
    wts = worktrees(repo)
    procs = processes([w["path"] for w in wts if os.path.isdir(w["path"])])
    rows = [describe(repo, w, procs, now) for w in wts]
    for row in rows:
        row["primary"] = row["path"] == primary
    heads = {ref: git("rev-parse", "--short=9", ref, cwd=repo)
             for ref in ("origin/main", "sourcehut/main")}
    report = {"generated_at": dt.datetime.now().astimezone().isoformat(timespec="seconds"),
              "host": os.uname().nodename, "heads": heads, "checkouts": rows}
    if args.live:
        url = os.environ.get("PHYSPROOF_DASH_URL") or "https://physproof.thisness.us"
        live = live_revision(url)
        h = live.get("git_hash")
        if h:
            live["on_origin_main"] = subprocess.run(
                ["git", "merge-base", "--is-ancestor", h, "origin/main"], cwd=repo,
                capture_output=True).returncode == 0
        report["live"] = live

    warnings = []
    for row in rows:
        if row.get("primary") and row.get("uncommitted"):
            warnings.append(f"the primary checkout has {row['uncommitted']} uncommitted entries; "
                            "make session / make end / the loop there will sweep them into one commit")
        if row.get("uncommitted") and row.get("last_commit_hours", 0) > 24 and not row.get("processes"):
            warnings.append(f"{row['path']}: {row['uncommitted']} uncommitted entries, no process, "
                            f"last commit {row['last_commit_hours']} h ago")
    sessions = {}
    for row in rows:
        if row.get("processes") and row.get("session_number"):
            sessions.setdefault(row["session_number"], []).append(row["path"])
    for number, paths in sessions.items():
        if len(paths) > 1:
            warnings.append(f"session {number} is claimed by {len(paths)} busy checkouts: " + ", ".join(paths))
    live = report.get("live", {})
    if live.get("git_hash") and live.get("on_origin_main") is False:
        warnings.append(f"the live dashboard runs {live['git_hash']}, which is not on origin/main")
    report["warnings"] = warnings

    if args.json:
        json.dump(report, sys.stdout, indent=1)
        print()
        return
    home = str(Path.home())
    print(f"Seats on {report['host']} at {report['generated_at']}")
    print("  origin/main {}   sourcehut/main {}".format(heads["origin/main"] or "?", heads["sourcehut/main"] or "?")
          + ("" if args.fetch else "   (not fetched; add --fetch)"))
    if "live" in report:
        print(f"  live dashboard: {live.get('git_hash') or live.get('error')}"
              + (f" (synced {live.get('synced_at')})" if live.get("synced_at") else ""))
    print()
    for row in rows:
        idle = not row.get("uncommitted") and not row.get("processes")
        if not args.all and idle and row.get("behind", 0) > 0 and row.get("last_commit_hours", 0) > 24 * 7:
            continue
        name = row["path"].replace(home, "~", 1) + ("  [primary]" if row.get("primary") else "")
        if row.get("missing"):
            print(f"{name}\n    folder missing (prunable)")
            continue
        pos = (f"{row['behind']} behind / {row['ahead']} ahead of origin/main"
               if "behind" in row else "no origin/main")
        sess = (f"session {row['session_number'] or '-'}, newest journal "
                f"{row['newest_journal'] or '-'}" + (f" ({row['journal_author']})" if row.get("journal_author") else ""))
        print(name)
        print(f"    {row['branch']}{'  locked' if row.get('locked') else ''} | {pos} | "
              f"{row.get('uncommitted', '?')} uncommitted | last commit {row.get('last_commit_hours', '?')} h ago")
        print(f"    {sess}")
        for p in row.get("processes", []):
            print(f"    running: [{p['pid']}] {p['cmd']}")
    if warnings:
        print("\nWarnings:")
        for w in warnings:
            print(f"  - {w}")


if __name__ == "__main__":
    main()

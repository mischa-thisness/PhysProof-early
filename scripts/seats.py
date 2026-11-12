#!/usr/bin/env python3
"""seats.py: who is working where in this repository, read-only.

Several authors work PhysProof at once: the autonomous loop and Claude
Remote Control threads in the main checkout or in .claude/worktrees/, the
Codex app in ~/.codex/worktrees/, and other machines through the remotes.
Nothing showed all of them in one place, so seats guessed: two threads
inferred the wrong owner for 97 uncommitted changes on 2026-10-11, and a
thread priced a proof target that Codex had already proved.

For every checkout of this repository (git worktree list) this prints the
branch, its distance from origin/main, how many entries are uncommitted, the
last commit time, the session number it holds (and whether that is a local
claim or just the committed value), the newest journal it sees, which agents
(Claude Code, Codex, Gemini CLI, Antigravity) have processes working inside it, and which lifecycle,
build and deploy scripts are running there. With --live it also reads the
live dashboard's revision. It changes nothing: every git call skips optional
locks, so it never rewrites an index; --fetch updates only the
remote-tracking refs of origin/main and sourcehut/main.

Usage:
  python3 scripts/seats.py [--fetch] [--live] [--json] [--all]
  --antigravity adds cached local Antigravity session metadata for these
  workspaces. Stored status is not live activity, a worktree binding or ownership.
  --all also lists checkouts with nothing uncommitted and nothing running
  that are more than 7 days behind (old merge and recovery trees).
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
import datetime as dt
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import threading
from urllib.parse import unquote, urlsplit
import urllib.request

# Read-only: never take index.lock or rewrite another seat's index.
os.environ["GIT_OPTIONAL_LOCKS"] = "0"

PROCESS_NAMES = {
    "session-loop.sh", "start-session.sh", "end-session.sh", "superend-session.sh",
    "deploy-dashboard.sh", "push-dashboard.sh", "dashboard-autosync.sh", "lake-build.sh",
    "lake", "lean", "emit-sysmetrics.py", "push-inverter.sh",
}
JOURNAL_RE = re.compile(r"^session-(\d+)\.md$")


def git(*args, cwd=None):
    result = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True)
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


_JOURNAL_CACHE_LOCK = threading.Lock()
_JOURNAL_CACHE = {}


def _scan_journal_dir(path):
    best = None
    journal_dir = Path(path) / "JOURNAL"
    try:
        with os.scandir(journal_dir) as it:
            for entry in it:
                m = JOURNAL_RE.match(entry.name)
                if m:
                    num = int(m.group(1))
                    if best is None or num > best:
                        best = num
    except OSError:
        return None, None
    if best is None:
        return None, None
    author = None
    try:
        with open(journal_dir / f"session-{best:03d}.md") as f:
            for _, line in zip(range(40), f):
                m = re.search(r"\bAuthor:\s*\**\s*([^*\n]+)", line)
                if m:
                    author = re.split(r" · |\. |\(", m.group(1))[0].strip(" .")
                    break
    except OSError:
        pass
    return best, author


def newest_journal(path, *, status=None):
    journal_dirty = status is None or any("JOURNAL/" in line or line.endswith(" JOURNAL")
                                          for line in status.splitlines())
    if not journal_dirty:
        tree_oid = git("rev-parse", "--verify", "-q", "HEAD:JOURNAL", cwd=path)
        if tree_oid:
            with _JOURNAL_CACHE_LOCK:
                cached = _JOURNAL_CACHE.get(tree_oid)
            if cached is not None:
                return cached
            res = _scan_journal_dir(path)
            with _JOURNAL_CACHE_LOCK:
                _JOURNAL_CACHE[tree_oid] = res
            return res
    return _scan_journal_dir(path)


def process_table():
    """pid -> (ppid, cmdline, cwd) for this user's processes; {} without /proc."""
    if not os.path.isdir("/proc"):
        return {}
    table, uid = {}, os.getuid()
    for pid in filter(str.isdigit, os.listdir("/proc")):
        try:
            if os.stat(f"/proc/{pid}").st_uid != uid:
                continue
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                cmd = f.read().replace(b"\0", b" ").decode(errors="replace").strip()
            with open(f"/proc/{pid}/status") as f:
                ppid = next((int(l.split()[1]) for l in f if l.startswith("PPid:")), 0)
            cwd = os.readlink(f"/proc/{pid}/cwd")
        except (OSError, ValueError):
            continue
        table[int(pid)] = (ppid, cmd, cwd)
    return table


def agent_of(cmd):
    """Identify known executable positions, never arbitrary argument mentions."""
    heads = [os.path.basename(t) for t in cmd.split()[:2]]
    if not heads:
        return None
    if heads[0].lower() == "antigravity":
        return "Antigravity"
    if heads[0] == "gemini" or (heads[0] == "node" and len(heads) > 1
                                and heads[1] == "gemini.js"
                                and "/@google/gemini-cli/" in cmd.split()[1]):
        return "Gemini CLI"
    if "codex" in heads or "/chatgpt/" in cmd.split(" ", 1)[0]:
        return "Codex"
    if "claude" in heads:
        return "Claude Code"
    return None


def process_label(cmd):
    """Keep useful program names without publishing command arguments/secrets."""
    runners = {"bash", "sh", "python", "python3", "node", "env", "timeout"}
    names = [os.path.basename(t) for t in cmd.split()[:6]]
    return " ".join(n for n in names if n in PROCESS_NAMES or n in runners)


def processes(checkouts, table):
    """Map checkout path -> {'agents': [...], 'processes': [...]} by process cwd.

    A process counts for an agent when the agent is the process itself or any
    of its ancestors: the Codex app server runs in $HOME, but the shells and
    tools it starts run inside the checkout.
    """
    roots = sorted((str(Path(c).resolve()) for c in checkouts), key=len, reverse=True)
    found = {r: {"agents": set(), "processes": []} for r in roots}
    for pid, (ppid, cmd, cwd) in table.items():
        root = next((r for r in roots if cwd == r or cwd.startswith(r + os.sep)), None)
        if root is None or not cmd:
            continue
        agent, p, seen = None, pid, 0
        while p in table and seen < 40 and agent is None:
            agent = agent_of(table[p][1])
            p, seen = table[p][0], seen + 1
        if agent:
            found[root]["agents"].add(agent)
        # Match whole program and script names among the first tokens, not
        # arguments that merely mention a path (a grep, sed or du over .lake).
        if PROCESS_NAMES.intersection(os.path.basename(t) for t in cmd.split()[:6]):
            found[root]["processes"].append({"pid": pid, "cmd": process_label(cmd)})
    return {r: {"agents": sorted(v["agents"]), "processes": v["processes"]} for r, v in found.items()}


def display_text(value, limit=160):
    """Render metadata as bounded plain text, including in terminal reports."""
    return re.sub(r"[\x00-\x1f\x7f-\x9f]", " ", str(value or ""))[:limit]


def antigravity_metadata(checkouts, database=None):
    """Read selected summary columns only; never messages, previews or raw blobs.

    Workspace URIs describe the app's workspace, not a conversation's actual
    shell cwd. A root workspace therefore matches only that root, not all of
    its linked/nested worktrees. Immutable read-only mode avoids creating WAL
    sidecars; an active WAL or changed main file makes this snapshot unavailable.
    """
    path = Path(database) if database is not None else (
        Path.home() / ".gemini/antigravity/conversation_summaries.db")
    path = path.expanduser().resolve()
    result = {"availability": "unavailable", "source": "local_summary_cache",
              "status_is_live": False, "establishes_ownership": False,
              "snapshot_kind": "checkpointed_database", "sessions": []}
    known = {str(Path(p).resolve()) for p in checkouts}

    def matches(raw):
        try:
            uris = json.loads(raw)
            if not isinstance(uris, list):
                return []
            paths = set()
            for uri in uris:
                if not isinstance(uri, str):
                    continue
                parsed = urlsplit(uri)
                if (parsed.scheme != "file" or parsed.netloc not in ("", "localhost")
                        or parsed.query or parsed.fragment):
                    continue
                candidate = Path(unquote(parsed.path))
                if candidate.is_absolute() and str(candidate.resolve()) in known:
                    paths.add(str(candidate.resolve()))
            return sorted(paths)
        except (ValueError, TypeError, OSError):
            return []

    if not path.is_file():
        result["reason"] = "summary_database_missing"
        return result
    wal = Path(str(path) + "-wal")

    def active_wal():
        return wal.exists() and wal.stat().st_size > 0

    def fingerprint():
        stat = path.stat()
        return stat.st_ino, stat.st_size, stat.st_mtime_ns

    try:
        before = fingerprint()
        if active_wal():
            result["reason"] = "uncheckpointed_wal_present"
            return result
        with closing(sqlite3.connect(path.resolve().as_uri() + "?mode=ro&immutable=1",
                                     uri=True, timeout=0.25)) as conn:
            conn.execute("PRAGMA query_only = ON")
            conn.create_function("matches_checkout", 1, lambda raw: bool(matches(raw)))
            rows = conn.execute("""SELECT conversation_id, title, last_modified_time,
                workspace_uris, status, not_fully_idle, killed, parent_conversation_id
                FROM conversation_summaries WHERE matches_checkout(workspace_uris)
                ORDER BY last_modified_time DESC LIMIT 100""").fetchall()
        if before != fingerprint() or active_wal():
            result["reason"] = "summary_database_changed_during_read"
            return result
        result["availability"] = "available"
        for cid, title, modified, uris, status, busy, killed, parent in rows:
            result["sessions"].append({
                "conversation_id": display_text(cid), "title": display_text(title),
                "last_modified_time": display_text(modified),
                "workspace_paths": matches(uris), "stored_status": display_text(status),
                "stored_not_fully_idle": bool(busy) if busy in (0, 1) else None,
                "stored_killed": bool(killed) if killed in (0, 1) else None,
                "parent_conversation_id": display_text(parent),
            })
        result["limit_reached"] = len(rows) == 100
    except (sqlite3.Error, OSError) as exc:
        result["reason"] = type(exc).__name__
    return result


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


def describe(wt, procs, now):
    path = wt["path"]
    row = {"path": path, "branch": wt.get("branch", "?"), "locked": wt.get("locked", False),
           "prunable": wt.get("prunable", False)}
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
    # .session-number is tracked, so every checkout made from the same commit
    # holds the same value. Only a changed or untracked file is a local claim.
    row["session_claimed"] = bool(git("status", "--porcelain", "--", ".session-number", cwd=path))
    row["newest_journal"], row["journal_author"] = newest_journal(path, status=status)
    p = procs.get(str(Path(path).resolve()), {"agents": [], "processes": []})
    row["agents"], row["processes"] = p["agents"], p["processes"]
    return row


def on_origin_main(repo, h):
    """True/False when known here; None when the commit is not in this repo."""
    if not h or subprocess.run(["git", "cat-file", "-e", f"{h}^{{commit}}"], cwd=repo,
                               capture_output=True).returncode != 0:
        return None
    rc = subprocess.run(["git", "merge-base", "--is-ancestor", h, "origin/main"], cwd=repo,
                        capture_output=True).returncode
    return {0: True, 1: False}.get(rc)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--fetch", action="store_true", help="fetch origin/main and sourcehut/main first")
    ap.add_argument("--live", action="store_true", help="read the live dashboard revision")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--all", action="store_true", help="include idle trees more than 7 days behind")
    ap.add_argument("--antigravity", action="store_true",
                    help="read cached local Antigravity session metadata for known workspaces")
    args = ap.parse_args()

    repo = git("rev-parse", "--show-toplevel")
    if not repo:
        sys.exit("seats.py: not inside a git checkout")
    common = Path(git("rev-parse", "--path-format=absolute", "--git-common-dir", cwd=repo))
    primary = str(common.parent)
    fetch_errors = {}
    if args.fetch:
        for remote in ("origin", "sourcehut"):
            if not git("remote", "get-url", remote, cwd=repo):
                continue
            try:
                r = subprocess.run(["git", "-c", "core.sshCommand=ssh -o ConnectTimeout=10 -o BatchMode=yes",
                                    "fetch", "-q", "--no-tags", remote, "main"], cwd=repo,
                                   env={**os.environ, "GIT_TERMINAL_PROMPT": "0"},
                                   capture_output=True, text=True, timeout=60)
                if r.returncode != 0:
                    fetch_errors[remote] = (r.stderr.strip().splitlines() or ["fetch failed"])[-1][:120]
            except (subprocess.TimeoutExpired, OSError) as exc:
                fetch_errors[remote] = type(exc).__name__
    now = int(dt.datetime.now().timestamp())
    wts = worktrees(repo)
    table = process_table()
    procs = processes([w["path"] for w in wts if os.path.isdir(w["path"])], table)
    if len(wts) > 1:
        with ThreadPoolExecutor(max_workers=8) as pool:
            rows = list(pool.map(lambda w: describe(w, procs, now), wts))
    else:
        rows = [describe(w, procs, now) for w in wts]
    for row in rows:
        row["primary"] = row["path"] == primary
    heads = {ref: git("rev-parse", "--short=9", ref, cwd=repo)
             for ref in ("origin/main", "sourcehut/main")}
    report = {"generated_at": dt.datetime.now().astimezone().isoformat(timespec="seconds"),
              "host": os.uname().nodename, "heads": heads, "checkouts": rows,
              "process_view": bool(table)}
    if fetch_errors:
        report["fetch_errors"] = fetch_errors
    if args.antigravity:
        report["antigravity"] = antigravity_metadata([w["path"] for w in wts])
        report["antigravity"]["app_process_observed"] = any(
            agent_of(cmd) == "Antigravity" for _, cmd, _ in table.values())
    if args.live:
        url = os.environ.get("PHYSPROOF_DASH_URL") or "https://physproof.thisness.us"
        live = live_revision(url)
        if live.get("git_hash"):
            live["on_origin_main"] = on_origin_main(repo, live["git_hash"])
        report["live"] = live

    warnings = []
    for row in rows:
        busy = row.get("agents") or row.get("processes")
        if row.get("primary") and row.get("uncommitted"):
            warnings.append(f"the primary checkout has {row['uncommitted']} uncommitted entries; "
                            "make session / make end / the loop there will sweep them into one commit")
        if row.get("uncommitted") and row.get("last_commit_hours", 0) > 24 and not busy:
            warnings.append(f"{row['path']}: {row['uncommitted']} uncommitted entries, no recognized "
                            f"process observed, last commit {row['last_commit_hours']} h ago; "
                            "this does not establish inactivity or abandonment")
    claims = {}
    for row in rows:
        if row.get("session_claimed") and row.get("session_number"):
            claims.setdefault(row["session_number"], []).append(row["path"])
    for number, paths in claims.items():
        if len(paths) > 1:
            warnings.append(f"session {number} is claimed in {len(paths)} checkouts: " + ", ".join(paths))
    live = report.get("live", {})
    if live.get("git_hash") and live.get("on_origin_main") is False:
        warnings.append(f"the live dashboard runs {live['git_hash']}, which is not on origin/main")
    if fetch_errors:
        warnings.append("fetch failed: " + "; ".join(f"{k}: {v}" for k, v in fetch_errors.items()))
    if not table:
        warnings.append("no /proc here, so running agents and processes are not shown")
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
        known = {True: "on origin/main", False: "NOT on origin/main",
                 None: "not in this repo; fetch first"}.get(live.get("on_origin_main"))
        print(f"  live dashboard: {live.get('git_hash') or live.get('error')}"
              + (f" ({known})" if live.get("git_hash") else "")
              + (f", synced {live.get('synced_at')}" if live.get("synced_at") else ""))
    print()
    for row in rows:
        idle = not row.get("uncommitted") and not row.get("agents") and not row.get("processes")
        if not args.all and idle and row.get("behind", 0) > 0 and row.get("last_commit_hours", 0) > 24 * 7:
            continue
        name = row["path"].replace(home, "~", 1) + ("  [primary]" if row.get("primary") else "")
        if row.get("missing"):
            state = "locked; git keeps the entry" if row.get("locked") else \
                    "prunable" if row.get("prunable") else "not prunable"
            print(f"{name}\n    folder missing ({state})")
            continue
        pos = (f"{row['behind']} behind / {row['ahead']} ahead of origin/main"
               if "behind" in row else "no origin/main")
        claim = "claimed here" if row.get("session_claimed") else "committed value"
        sess = (f"session {row['session_number'] or '-'} ({claim}), newest journal "
                f"{row['newest_journal'] or '-'}" + (f" ({row['journal_author']})" if row.get("journal_author") else ""))
        print(name)
        print(f"    {row['branch']}{'  locked' if row.get('locked') else ''} | {pos} | "
              f"{row.get('uncommitted', '?')} uncommitted | last commit {row.get('last_commit_hours', '?')} h ago")
        print(f"    {sess}")
        if row.get("agents"):
            print(f"    agent process ancestry observed here: {', '.join(row['agents'])}")
        for p in row.get("processes", []):
            print(f"    running: [{p['pid']}] {p['cmd']}")
    if args.antigravity:
        ag = report["antigravity"]
        print("\nAntigravity cached session metadata (checkpoint only; not live activity or ownership):")
        print(f"  availability: {ag['availability']}; app process observed: {ag['app_process_observed']}")
        if ag.get("reason"):
            print(f"  reason: {ag['reason']}")
        for session in ag["sessions"]:
            print(f"  {session['title'] or '(untitled)'} [{session['conversation_id']}]")
            print(f"    stored: {session['stored_status'] or '(unknown)'}, "
                  f"not_fully_idle={session['stored_not_fully_idle']}, killed={session['stored_killed']}; "
                  f"modified {session['last_modified_time'] or '(unknown)'}")
            print(f"    app workspace: {', '.join(session['workspace_paths'])}")
        if ag.get("limit_reached"):
            print("  Showing at most 100 matching cached summaries.")
    if warnings:
        print("\nWarnings:")
        for w in warnings:
            print(f"  - {w}")


if __name__ == "__main__":
    main()

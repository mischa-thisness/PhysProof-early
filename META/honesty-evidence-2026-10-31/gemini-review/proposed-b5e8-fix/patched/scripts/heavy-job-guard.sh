#!/usr/bin/env bash
# heavy-job-guard.sh — Shared cross-worktree heavy-job lock and truthful resource receipt wrapper.
#
# Serializes heavy verification/build jobs (whole-environment replay, 6-kernel
# export/check, full lake builds) across cooperating worktrees sharing one Git
# common directory (.git/physproof-coordination/heavy-job.lock), while preserving
# strict worktree isolation, isolating the job in its own process group/session
# with subreaper cleanup so no descendant survives lock release, and recording
# queue wait, configured/advisory worker count, timeout, signal/startup status,
# and runtime in a JSON receipt.
#
# Usage:
#   bash scripts/heavy-job-guard.sh --status
#   bash scripts/heavy-job-guard.sh --task <task> --workers <N> --timeout <sec> \
#     [--wait-timeout <sec>] [--seat <seat>] [--receipt <json-path>] -- <command...>

set -euo pipefail

STATUS_MODE=false
TASK=""
SEAT="${PHYSPROOF_SEAT:-}"
AGENT="${PHYSPROOF_AGENT:-unknown}"
WORKERS="${ENVCHECK_WORKERS:-1}"
JOB_TIMEOUT=1800
WAIT_TIMEOUT=1800
RECEIPT_PATH=""

while [ $# -gt 0 ]; do
    case "$1" in
        --status)
            STATUS_MODE=true
            shift
            ;;
        --task)
            TASK="${2:-}"
            shift 2
            ;;
        --seat)
            SEAT="${2:-}"
            shift 2
            ;;
        --workers)
            WORKERS="${2:-}"
            shift 2
            ;;
        --timeout)
            JOB_TIMEOUT="${2:-}"
            shift 2
            ;;
        --wait-timeout)
            WAIT_TIMEOUT="${2:-}"
            shift 2
            ;;
        --receipt)
            RECEIPT_PATH="${2:-}"
            shift 2
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "ERROR: unknown heavy-job-guard argument: $1" >&2
            exit 2
            ;;
    esac
done

COMMON_DIR=$(git rev-parse --git-common-dir 2>/dev/null || echo ".git")
COORD_DIR="${PHYSPROOF_HEAVY_LOCK_DIR:-$COMMON_DIR/physproof-coordination}"
mkdir -p "$COORD_DIR"
LOCK_FILE="$COORD_DIR/heavy-job.lock"
HOLDER_FILE="$COORD_DIR/heavy-job.holder.json"

if $STATUS_MODE; then
    if [ -e "$LOCK_FILE" ] && ! flock -n "$LOCK_FILE" -c true 2>/dev/null; then
        python3 - "$HOLDER_FILE" <<'PY'
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
holder = json.loads(p.read_text()) if p.is_file() else {}
print(json.dumps({"state": "busy", "holder": holder}, indent=2))
PY
    else
        echo '{"state": "free", "holder": null}'
    fi
    exit 0
fi

if [ -z "$TASK" ]; then
    echo "ERROR: --task is required" >&2
    exit 2
fi
if [ $# -eq 0 ]; then
    echo "ERROR: command after -- is required" >&2
    exit 2
fi
if ! [[ "$WORKERS" =~ ^[1-9][0-9]*$ ]] || [ "$WORKERS" -gt 64 ]; then
    echo "ERROR: --workers must be a positive integer between 1 and 64" >&2
    exit 2
fi
if ! [[ "$JOB_TIMEOUT" =~ ^[0-9]+$ ]] || ! [[ "$WAIT_TIMEOUT" =~ ^[0-9]+$ ]]; then
    echo "ERROR: --timeout and --wait-timeout must be non-negative integers" >&2
    exit 2
fi

if [ -z "$SEAT" ]; then
    case "$AGENT" in
        Gemini*|gemini*) SEAT="gemini" ;;
        Codex*|codex*)   SEAT="codex" ;;
        Claude*|claude*) SEAT="claude" ;;
        *)               SEAT="unknown" ;;
    esac
fi

WORKTREE=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
HEAD_SHA=$(git rev-parse HEAD 2>/dev/null || echo "unknown")

exec python3 - "$LOCK_FILE" "$HOLDER_FILE" "$SEAT" "$AGENT" "$TASK" "$WORKTREE" "$HEAD_SHA" \
    "$WORKERS" "$JOB_TIMEOUT" "$WAIT_TIMEOUT" "$RECEIPT_PATH" "$@" <<'PY'
import ctypes
from datetime import datetime, timezone
import errno
import fcntl
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

(
    lock_file,
    holder_file,
    seat,
    agent,
    task,
    worktree,
    head_sha,
    workers_s,
    timeout_s,
    wait_timeout_s,
    receipt_path,
    *cmd,
) = sys.argv[1:]

configured_workers = int(workers_s)
job_timeout = int(timeout_s)
wait_timeout = int(wait_timeout_s)
self_pid = os.getpid()

# Become a child subreaper on Linux (PR_SET_CHILD_SUBREAPER = 36) so any
# reparented grandchild/descendant stays attached to this guard until reaped.
if sys.platform.startswith("linux"):
    try:
        libc = ctypes.CDLL(None, use_errno=True)
        libc.prctl(36, 1, 0, 0, 0)
    except Exception:
        pass

received_sig = None

def _sig_handler(signum, _frame):
    global received_sig
    if received_sig is None:
        received_sig = signum

for _s in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
    signal.signal(_s, _sig_handler)

def iso_now():
    return datetime.now(timezone.utc).isoformat()

def sig_name(signum):
    if signum is None:
        return None
    try:
        return signal.Signals(signum).name
    except Exception:
        return f"SIG{signum}"

def write_receipt(payload):
    if not receipt_path:
        return
    p = Path(receipt_path)
    p.parent.mkdir(parents=True, exist_ok=True)
    tmp = p.with_suffix(p.suffix + ".tmp")
    tmp.write_text(json.dumps(payload, indent=2) + "\n")
    tmp.replace(p)

def discover_job_pids(pgid):
    """Return all live (non-zombie) PIDs belonging to session/pgid or descended from self_pid."""
    found = set()
    proc_root = Path("/proc")
    if not proc_root.is_dir():
        return found
    parent_map = {}
    for entry in proc_root.iterdir():
        name = entry.name
        if not name.isdigit():
            continue
        pid = int(name)
        if pid == self_pid:
            continue
        try:
            raw = (entry / "stat").read_text()
            rparen = raw.rfind(")")
            if rparen < 0:
                continue
            fields = raw[rparen + 2 :].split()
            state = fields[0]
            ppid = int(fields[1])
            pgrp = int(fields[2])
            sid = int(fields[3])
            if state == "Z":
                continue
            parent_map[pid] = ppid
            if pgid is not None and (pgrp == pgid or sid == pgid or pid == pgid):
                found.add(pid)
        except Exception:
            continue
    # Walk parent_map from self_pid and found PIDs to include any reparented or new-session children
    frontier = {self_pid} | set(found)
    changed = True
    while changed:
        changed = False
        for pid, ppid in parent_map.items():
            if pid not in found and ppid in frontier:
                found.add(pid)
                frontier.add(pid)
                changed = True
    return found

def reap_available_children(proc):
    """Reap adopted children only after Popen has reaped the direct child."""
    # Popen owns the direct child's wait status. A generic waitpid(-1) while it
    # is still running can steal a later nonzero exit and make poll() report 0.
    # Adopted zombies are therefore retained until the direct child exits.
    if proc is None or proc.poll() is None:
        return
    while True:
        try:
            pid, _status = os.waitpid(-1, os.WNOHANG)
            if pid == 0:
                break
        except ChildProcessError:
            break
        except OSError:
            break

def terminate_and_reap_tree(proc, pgid, grace_seconds=0.25):
    """Terminate and reap the entire job process group/session and all descendants before releasing lock."""
    if proc is None and pgid is None:
        return
    # 1. Send SIGTERM to process group and any discovered descendants
    live = discover_job_pids(pgid)
    if pgid is not None:
        try:
            os.killpg(pgid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        except PermissionError:
            pass
    for pid in live:
        try:
            os.kill(pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        except PermissionError:
            pass

    t_deadline = time.monotonic() + grace_seconds
    while time.monotonic() < t_deadline:
        reap_available_children(proc)
        live = discover_job_pids(pgid)
        pg_alive = False
        if pgid is not None:
            try:
                os.killpg(pgid, 0)
                pg_alive = True
            except ProcessLookupError:
                pg_alive = False
            except PermissionError:
                pg_alive = True
        if not live and not pg_alive:
            break
        time.sleep(0.02)

    # 2. Escalate to SIGKILL for anything still alive
    live = discover_job_pids(pgid)
    if pgid is not None:
        try:
            os.killpg(pgid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        except PermissionError:
            pass
    for pid in live:
        try:
            os.kill(pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        except PermissionError:
            pass

    # 3. Wait until all descendants and process group members are dead and reaped
    kill_deadline = time.monotonic() + 5.0
    while time.monotonic() < kill_deadline:
        reap_available_children(proc)
        live = discover_job_pids(pgid)
        for pid in live:
            try:
                os.kill(pid, signal.SIGKILL)
            except Exception:
                pass
        pg_alive = False
        if pgid is not None:
            try:
                os.killpg(pgid, 0)
                pg_alive = True
            except ProcessLookupError:
                pg_alive = False
            except PermissionError:
                pg_alive = True
        if not live and not pg_alive:
            break
        time.sleep(0.02)
    reap_available_children(proc)

queued_at = iso_now()
t_queue_start = time.monotonic()
lock_fd = os.open(lock_file, os.O_CREAT | os.O_RDWR | getattr(os, "O_CLOEXEC", 0), 0o600)
contended = False
prior_holder = None

try:
    fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    contended = True
    try:
        if Path(holder_file).is_file():
            prior_holder = json.loads(Path(holder_file).read_text())
    except Exception:
        prior_holder = None
    deadline = t_queue_start + wait_timeout if wait_timeout > 0 else None
    while True:
        if received_sig is not None:
            queue_wait = round(time.monotonic() - t_queue_start, 3)
            code = 128 + int(received_sig)
            receipt = {
                "schema_version": 1,
                "status": "interrupted",
                "seat": seat,
                "agent": agent,
                "task": task,
                "worktree": worktree,
                "head": head_sha,
                "command": cmd,
                "configured_workers": configured_workers,
                "workers_mode": "configured_advisory",
                "actual_workers": None,
                "timeout_seconds": job_timeout,
                "wait_timeout_seconds": wait_timeout,
                "contended_at_entry": True,
                "prior_holder": prior_holder,
                "queued_at": queued_at,
                "started_at": None,
                "finished_at": iso_now(),
                "queue_wait_seconds": queue_wait,
                "run_duration_seconds": 0.0,
                "exit_code": code,
                "timed_out": False,
                "signal": sig_name(received_sig),
                "startup_error": None,
            }
            write_receipt(receipt)
            os.close(lock_fd)
            sys.exit(code)
        try:
            fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
            break
        except BlockingIOError:
            if deadline is not None and time.monotonic() >= deadline:
                queue_wait = round(time.monotonic() - t_queue_start, 3)
                receipt = {
                    "schema_version": 1,
                    "status": "queue_timeout",
                    "seat": seat,
                    "agent": agent,
                    "task": task,
                    "worktree": worktree,
                    "head": head_sha,
                    "command": cmd,
                    "configured_workers": configured_workers,
                    "workers_mode": "configured_advisory",
                    "actual_workers": None,
                    "timeout_seconds": job_timeout,
                    "wait_timeout_seconds": wait_timeout,
                    "contended_at_entry": True,
                    "prior_holder": prior_holder,
                    "queued_at": queued_at,
                    "started_at": None,
                    "finished_at": iso_now(),
                    "queue_wait_seconds": queue_wait,
                    "run_duration_seconds": 0.0,
                    "exit_code": 125,
                    "timed_out": False,
                    "signal": None,
                    "startup_error": None,
                }
                write_receipt(receipt)
                os.close(lock_fd)
                sys.stderr.write(f"ERROR: heavy-job lock busy for {wait_timeout}s (holder: {prior_holder})\n")
                sys.exit(125)
            time.sleep(0.05)

queue_wait = round(time.monotonic() - t_queue_start, 3)
started_at = iso_now()
t_run_start = time.monotonic()

holder_payload = {
    "pid": self_pid,
    "seat": seat,
    "agent": agent,
    "task": task,
    "worktree": worktree,
    "head": head_sha,
    "command": cmd,
    "configured_workers": configured_workers,
    "workers_mode": "configured_advisory",
    "actual_workers": None,
    "timeout_seconds": job_timeout,
    "started_at": started_at,
}
try:
    Path(holder_file).write_text(json.dumps(holder_payload, indent=2) + "\n")
except Exception:
    pass

timed_out = False
startup_error = None
status = "ok"
exit_code = 0
proc = None
pgid = None

try:
    env = {
        **os.environ,
        "ENVCHECK_WORKERS": str(configured_workers),
        "PHYSPROOF_ENVCHECK_WORKERS": str(configured_workers),
    }
    try:
        proc = subprocess.Popen(
            cmd,
            env=env,
            start_new_session=True,
            close_fds=True,
        )
        pgid = proc.pid
    except OSError as exc:
        startup_error = f"{type(exc).__name__}: {exc}"
        status = "startup_failed"
        exit_code = 127 if exc.errno == errno.ENOENT else 126

    if proc is not None:
        while True:
            rc = proc.poll()
            if rc is not None:
                if received_sig is not None:
                    status = "interrupted"
                    exit_code = 128 + int(received_sig)
                elif rc < 0:
                    status = "interrupted"
                    exit_code = 128 + (-rc)
                    if received_sig is None:
                        received_sig = -rc
                else:
                    exit_code = rc
                    status = "ok" if exit_code == 0 else "failed"
                break
            if received_sig is not None:
                status = "interrupted"
                exit_code = 128 + int(received_sig)
                break
            if job_timeout > 0 and (time.monotonic() - t_run_start) >= job_timeout:
                timed_out = True
                status = "timeout"
                exit_code = 124
                break
            reap_available_children(proc)
            time.sleep(0.02)
finally:
    # Terminate and reap the entire job process group/session and any reparented
    # descendants BEFORE writing the receipt or releasing the shared lock.
    if proc is not None:
        terminate_and_reap_tree(proc, pgid)
    run_duration = round(time.monotonic() - t_run_start, 3)
    finished_at = iso_now()
    receipt = {
        "schema_version": 1,
        "status": status,
        "seat": seat,
        "agent": agent,
        "task": task,
        "worktree": worktree,
        "head": head_sha,
        "command": cmd,
        "configured_workers": configured_workers,
        "workers_mode": "configured_advisory",
        "actual_workers": None,
        "timeout_seconds": job_timeout,
        "wait_timeout_seconds": wait_timeout,
        "contended_at_entry": contended,
        "prior_holder": prior_holder,
        "queued_at": queued_at,
        "started_at": started_at,
        "finished_at": finished_at,
        "queue_wait_seconds": queue_wait,
        "run_duration_seconds": run_duration,
        "exit_code": exit_code,
        "timed_out": timed_out,
        "signal": sig_name(received_sig),
        "startup_error": startup_error,
    }
    try:
        write_receipt(receipt)
    finally:
        try:
            if Path(holder_file).is_file():
                Path(holder_file).unlink()
        except Exception:
            pass
        try:
            fcntl.flock(lock_fd, fcntl.LOCK_UN)
        finally:
            os.close(lock_fd)

sys.exit(exit_code)
PY

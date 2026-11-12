#!/usr/bin/env bash
# heavy-job-guard.sh — Shared cross-worktree heavy-job lock and truthful resource receipt wrapper.
#
# Serializes heavy verification/build jobs (whole-environment replay, 6-kernel
# export/check, full lake builds) across cooperating worktrees sharing one Git
# common directory (.git/physproof-coordination/heavy-job.lock), while preserving
# strict worktree isolation, isolating the job in its own process group/session
# with Linux subreaper cleanup, single-owner direct-child exit-status tracking,
# explicit residual-descendant reporting and budget gating, and recording queue
# wait, configured/advisory worker count, timeout, signal/startup status, and
# runtime in a JSON receipt.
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
NO_WAIT=false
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
        --no-wait)
            NO_WAIT=true
            WAIT_TIMEOUT=0
            shift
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
LOCK_FILE="$COORD_DIR/heavy-job.lock"
HOLDER_FILE="$COORD_DIR/heavy-job.holder.json"

if $STATUS_MODE; then
    python3 - "$LOCK_FILE" "$HOLDER_FILE" <<'PY'
import fcntl
import json
import os
from pathlib import Path
import sys

lock_file = Path(sys.argv[1])
holder_file = Path(sys.argv[2])

def pid_is_live(pid):
    if not isinstance(pid, int) or pid <= 0:
        return False
    stat_path = Path(f"/proc/{pid}/stat")
    if stat_path.is_file():
        try:
            raw = stat_path.read_text()
            rparen = raw.rfind(")")
            if rparen >= 0:
                state = raw[rparen + 2 :].split()[0]
                return state != "Z"
        except Exception:
            pass
    try:
        os.kill(pid, 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True

def pgid_has_live(pgid):
    if not isinstance(pgid, int) or pgid <= 0:
        return False
    proc_root = Path("/proc")
    if proc_root.is_dir():
        for entry in proc_root.iterdir():
            if not entry.name.isdigit():
                continue
            try:
                raw = (entry / "stat").read_text()
                rparen = raw.rfind(")")
                if rparen < 0:
                    continue
                fields = raw[rparen + 2 :].split()
                if fields[0] == "Z":
                    continue
                if int(fields[2]) == pgid or int(fields[3]) == pgid:
                    return True
            except Exception:
                continue
    return False

lock_busy = False
if lock_file.exists():
    fd = os.open(str(lock_file), os.O_RDWR)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        fcntl.flock(fd, fcntl.LOCK_UN)
    except BlockingIOError:
        lock_busy = True
    finally:
        os.close(fd)

holder = None
if holder_file.is_file():
    try:
        holder = json.loads(holder_file.read_text())
    except Exception:
        holder = {}

if lock_busy:
    print(json.dumps({"state": "busy", "holder": holder}, indent=2))
    sys.exit(0)

if isinstance(holder, dict):
    res_pids = [p for p in holder.get("residual_pids", []) if pid_is_live(p)]
    pgid = holder.get("job_pgid")
    if res_pids or pgid_has_live(pgid):
        holder["residual_pids"] = res_pids
        print(json.dumps({"state": "busy_residual", "holder": holder}, indent=2))
        sys.exit(0)

print('{"state": "free", "holder": null}')
PY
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

PASSTHROUGH_REASON=""
if [ "${PHYSPROOF_SKIP_HEAVY_GUARD:-}" = "1" ]; then
    PASSTHROUGH_REASON="skip_env"
elif [ "${PHYSPROOF_HEAVY_JOB_HELD:-}" = "1" ]; then
    PASSTHROUGH_REASON="reentrant_held"
fi

if [ -n "$PASSTHROUGH_REASON" ] && [ -z "$RECEIPT_PATH" ] && [ "$JOB_TIMEOUT" = "0" ]; then
    ENVCHECK_WORKERS="$WORKERS" PHYSPROOF_ENVCHECK_WORKERS="$WORKERS" exec "$@"
fi

if [ -z "$PASSTHROUGH_REASON" ]; then
    mkdir -p "$COORD_DIR"
fi

export PHYSPROOF_HEAVY_INTERNAL_NO_WAIT=$($NO_WAIT && echo 1 || echo 0)
export PHYSPROOF_HEAVY_INTERNAL_PASSTHROUGH="$PASSTHROUGH_REASON"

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
no_wait = os.environ.pop("PHYSPROOF_HEAVY_INTERNAL_NO_WAIT", "0") == "1"
passthrough_reason = os.environ.pop("PHYSPROOF_HEAVY_INTERNAL_PASSTHROUGH", "")
self_pid = os.getpid()
cleanup_grace_seconds = float(os.environ.get("PHYSPROOF_HEAVY_CLEANUP_GRACE_SEC", "0.25"))
cleanup_kill_wait_seconds = float(os.environ.get("PHYSPROOF_HEAVY_CLEANUP_WAIT_SEC", "5.0"))

# Become a child subreaper on Linux (PR_SET_CHILD_SUBREAPER = 36) so any
# reparented grandchild/descendant stays attached to this guard until reaped.
subreaper_enabled = False
subreaper_error = None
if sys.platform.startswith("linux"):
    try:
        libc = ctypes.CDLL(None, use_errno=True)
        rc = libc.prctl(36, 1, 0, 0, 0)
        if rc == 0:
            subreaper_enabled = True
        else:
            err = ctypes.get_errno()
            subreaper_error = f"prctl(PR_SET_CHILD_SUBREAPER) returned {rc} (errno {err})"
    except Exception as exc:
        subreaper_error = f"{type(exc).__name__}: {exc}"
else:
    subreaper_error = f"unsupported platform: {sys.platform}"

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

proc_discovery_errors = 0

def pid_is_live(pid):
    if not isinstance(pid, int) or pid <= 0:
        return False
    stat_path = Path(f"/proc/{pid}/stat")
    if stat_path.is_file():
        try:
            raw = stat_path.read_text()
            rparen = raw.rfind(")")
            if rparen >= 0:
                state = raw[rparen + 2 :].split()[0]
                return state != "Z"
        except Exception:
            pass
    try:
        os.kill(pid, 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True

def discover_job_pids(pgid):
    """Return all live (non-zombie) PIDs belonging to session/pgid or descended from self_pid."""
    global proc_discovery_errors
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
        except (FileNotFoundError, ProcessLookupError):
            continue
        except Exception:
            proc_discovery_errors += 1
            continue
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
    """Single-owner non-blocking reaper that preserves direct-child exit status on proc.returncode.

    If proc is None, refuses to call waitpid(-1) so the direct Popen child's
    exit status can never be consumed and discarded behind Popen.poll()'s back.
    """
    if proc is None:
        return None
    while True:
        try:
            pid, wait_status = os.waitpid(-1, os.WNOHANG)
            if pid == 0:
                break
            if pid == proc.pid:
                proc.returncode = os.waitstatus_to_exitcode(wait_status)
        except ChildProcessError:
            break
        except OSError:
            break
    if proc.returncode is None:
        try:
            proc.poll()
        except Exception:
            pass
    return proc.returncode

def terminate_and_reap_tree(proc, pgid):
    """Terminate and reap the job process group/session and all descendants.

    Returns sorted list of any residual live PIDs that survived SIGKILL + wait.
    """
    if proc is None and pgid is None:
        return []
    live = discover_job_pids(pgid)
    if pgid is not None:
        try:
            os.killpg(pgid, signal.SIGTERM)
        except (ProcessLookupError, PermissionError):
            pass
    for pid in live:
        try:
            os.kill(pid, signal.SIGTERM)
        except (ProcessLookupError, PermissionError):
            pass

    t_deadline = time.monotonic() + cleanup_grace_seconds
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
            return []
        time.sleep(0.02)

    live = discover_job_pids(pgid)
    if pgid is not None:
        try:
            os.killpg(pgid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass
    for pid in live:
        try:
            os.kill(pid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass

    kill_deadline = time.monotonic() + cleanup_kill_wait_seconds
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
            return []
        time.sleep(0.02)

    reap_available_children(proc)
    return sorted(discover_job_pids(pgid))

def check_holder_residuals():
    if not Path(holder_file).is_file():
        return None, []
    try:
        h = json.loads(Path(holder_file).read_text())
    except Exception:
        return None, []
    res = [p for p in h.get("residual_pids", []) if pid_is_live(p)]
    pgid = h.get("job_pgid")
    if isinstance(pgid, int) and pgid > 0:
        for p in discover_job_pids(pgid):
            if p not in res:
                res.append(p)
    return h, sorted(res)

queued_at = iso_now()
t_queue_start = time.monotonic()
lock_fd = None if passthrough_reason else os.open(lock_file, os.O_CREAT | os.O_RDWR | getattr(os, "O_CLOEXEC", 0), 0o600)
contended = False
prior_holder = None
deadline = t_queue_start if no_wait else (t_queue_start + wait_timeout if wait_timeout > 0 else None)

while not passthrough_reason:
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
            "contended_at_entry": contended,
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
            "subreaper_enabled": subreaper_enabled,
            "subreaper_error": subreaper_error,
            "cleanup_complete": True,
            "residual_pids": [],
            "proc_discovery_errors": proc_discovery_errors,
        }
        write_receipt(receipt)
        os.close(lock_fd)
        sys.exit(code)
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        # Even after flock acquisition, refuse to reuse the budget if a prior
        # holder recorded residual live descendants that have not yet exited.
        h_prev, live_res = check_holder_residuals()
        if live_res:
            contended = True
            prior_holder = h_prev
            fcntl.flock(lock_fd, fcntl.LOCK_UN)
            raise BlockingIOError("Residual descendants from prior job still alive")
        break
    except BlockingIOError:
        if not contended:
            contended = True
            try:
                if Path(holder_file).is_file():
                    prior_holder = json.loads(Path(holder_file).read_text())
            except Exception:
                prior_holder = None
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
                "subreaper_enabled": subreaper_enabled,
                "subreaper_error": subreaper_error,
                "cleanup_complete": True,
                "residual_pids": [],
                "proc_discovery_errors": proc_discovery_errors,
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
    "job_pgid": None,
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
    "residual_pids": [],
}
if not passthrough_reason:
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
residual_pids = []
cleanup_complete = True

try:
    env = {
        **os.environ,
        "ENVCHECK_WORKERS": str(configured_workers),
        "PHYSPROOF_ENVCHECK_WORKERS": str(configured_workers),
    }
    if passthrough_reason != "skip_env":
        env["PHYSPROOF_HEAVY_JOB_HELD"] = "1"
    try:
        proc = subprocess.Popen(
            cmd,
            env=env,
            start_new_session=True,
            close_fds=True,
        )
        pgid = proc.pid
        holder_payload["job_pgid"] = pgid
        if not passthrough_reason:
            try:
                Path(holder_file).write_text(json.dumps(holder_payload, indent=2) + "\n")
            except Exception:
                pass
    except OSError as exc:
        startup_error = f"{type(exc).__name__}: {exc}"
        status = "startup_failed"
        exit_code = 127 if exc.errno == errno.ENOENT else 126

    if proc is not None:
        while True:
            rc = reap_available_children(proc)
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
            time.sleep(0.02)
finally:
    if proc is not None:
        residual_pids = terminate_and_reap_tree(proc, pgid)
        cleanup_complete = len(residual_pids) == 0
        if not cleanup_complete:
            if status == "ok":
                status = "cleanup_incomplete"
            if exit_code == 0:
                exit_code = 125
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
        "subreaper_enabled": subreaper_enabled,
        "subreaper_error": subreaper_error,
        "cleanup_complete": cleanup_complete,
        "residual_pids": residual_pids,
        "proc_discovery_errors": proc_discovery_errors,
    }
    if passthrough_reason:
        receipt["passthrough_reason"] = passthrough_reason
    try:
        write_receipt(receipt)
    finally:
        if not passthrough_reason and lock_fd is not None:
            if cleanup_complete:
                try:
                    if Path(holder_file).is_file():
                        Path(holder_file).unlink()
                except Exception:
                    pass
            else:
                holder_payload["state"] = "residual_descendants"
                holder_payload["residual_pids"] = residual_pids
                holder_payload["finished_at"] = finished_at
                try:
                    Path(holder_file).write_text(json.dumps(holder_payload, indent=2) + "\n")
                except Exception:
                    pass
            try:
                fcntl.flock(lock_fd, fcntl.LOCK_UN)
            finally:
                os.close(lock_fd)

sys.exit(exit_code)
PY

#!/usr/bin/env bash
# heavy-job-guard.sh — Shared cross-worktree heavy-job lock and truthful resource receipt wrapper.
#
# Serializes heavy verification/build jobs (whole-environment replay, 6-kernel
# export/check, full lake builds) across cooperating worktrees sharing one Git
# common directory (.git/physproof-coordination/heavy-job.lock), while preserving
# strict worktree isolation and recording actual queue wait, worker count,
# timeout, and runtime in a JSON receipt.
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

python3 - "$LOCK_FILE" "$HOLDER_FILE" "$SEAT" "$AGENT" "$TASK" "$WORKTREE" "$HEAD_SHA" \
    "$WORKERS" "$JOB_TIMEOUT" "$WAIT_TIMEOUT" "$RECEIPT_PATH" "$@" <<'PY'
from datetime import datetime, timezone
import fcntl
import json
import os
from pathlib import Path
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

workers = int(workers_s)
job_timeout = int(timeout_s)
wait_timeout = int(wait_timeout_s)

def iso_now():
    return datetime.now(timezone.utc).isoformat()

def write_receipt(payload):
    if not receipt_path:
        return
    p = Path(receipt_path)
    p.parent.mkdir(parents=True, exist_ok=True)
    tmp = p.with_suffix(p.suffix + ".tmp")
    tmp.write_text(json.dumps(payload, indent=2) + "\n")
    tmp.replace(p)

queued_at = iso_now()
t_queue_start = time.monotonic()
lock_fd = os.open(lock_file, os.O_CREAT | os.O_RDWR, 0o600)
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
                    "workers": workers,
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
                }
                write_receipt(receipt)
                sys.stderr.write(f"ERROR: heavy-job lock busy for {wait_timeout}s (holder: {prior_holder})\n")
                sys.exit(125)
            time.sleep(0.1)

queue_wait = round(time.monotonic() - t_queue_start, 3)
started_at = iso_now()
t_run_start = time.monotonic()

holder_payload = {
    "pid": os.getpid(),
    "seat": seat,
    "agent": agent,
    "task": task,
    "worktree": worktree,
    "head": head_sha,
    "command": cmd,
    "workers": workers,
    "timeout_seconds": job_timeout,
    "started_at": started_at,
}
try:
    Path(holder_file).write_text(json.dumps(holder_payload, indent=2) + "\n")
except Exception:
    pass

timed_out = False
exit_code = 0
try:
    env = {**os.environ, "ENVCHECK_WORKERS": str(workers), "PHYSPROOF_ENVCHECK_WORKERS": str(workers)}
    proc = subprocess.run(
        cmd,
        env=env,
        timeout=(job_timeout if job_timeout > 0 else None),
    )
    exit_code = proc.returncode
except subprocess.TimeoutExpired:
    timed_out = True
    exit_code = 124
finally:
    run_duration = round(time.monotonic() - t_run_start, 3)
    finished_at = iso_now()
    try:
        if Path(holder_file).is_file():
            Path(holder_file).unlink()
    except Exception:
        pass
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_UN)
    finally:
        os.close(lock_fd)

receipt = {
    "schema_version": 1,
    "status": "timeout" if timed_out else ("ok" if exit_code == 0 else "failed"),
    "seat": seat,
    "agent": agent,
    "task": task,
    "worktree": worktree,
    "head": head_sha,
    "command": cmd,
    "workers": workers,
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
}
write_receipt(receipt)
sys.exit(exit_code)
PY
